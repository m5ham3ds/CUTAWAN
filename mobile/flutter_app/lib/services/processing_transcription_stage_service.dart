import 'dart:async';

import '../domain/project_contract.dart';
import '../domain/transcript_contract.dart';
import 'ai_model_gateway.dart';
import 'deepgram_transcription_service.dart';
import 'local_project_repository.dart';
import 'processing_job_service.dart';
import 'whisper_transcription_service.dart';

typedef ProcessingTranscriptionEngineResolver = Future<String> Function();
typedef ProcessingTranscriptionRunner = Future<CutawanTranscript> Function({
  required CutawanProject project,
  required String engineId,
  void Function(int percent)? onProgress,
  void Function(String stage, int? percent)? onStage,
});

class ProcessingTranscriptionStageResult {
  const ProcessingTranscriptionStageResult({
    required this.transcript,
    required this.engineId,
  });

  final CutawanTranscript transcript;
  final String engineId;

  String get engineLabel => engineId.startsWith('deepgram:')
      ? 'Deepgram السحابي'
      : 'Whisper المحلي';
}

/// Transcription execution and transcript persistence without widget state.
/// Audio extraction is exposed by the application-context media FlutterPlugin,
/// which is registered in both foreground and WorkManager headless engines.
class ProcessingTranscriptionStageService {
  ProcessingTranscriptionStageService({
    required LocalProjectRepository repository,
    ProcessingJobService? jobs,
    ProcessingTranscriptionEngineResolver? engineResolver,
    ProcessingTranscriptionRunner? runner,
  })  : _repository = repository,
        _jobs = jobs ?? ProcessingJobService(repository: repository),
        _engineResolver = engineResolver ?? _resolveConfiguredEngine,
        _runner = runner ?? _runConfiguredTranscription;

  final LocalProjectRepository _repository;
  final ProcessingJobService _jobs;
  final ProcessingTranscriptionEngineResolver _engineResolver;
  final ProcessingTranscriptionRunner _runner;

  /// Maps the selected engine key to the identifier persisted by its provider.
  /// The app key is "whisper-base", while the catalog descriptor is "base".
  static String transcriptModelIdForEngine(String engineId) {
    final normalized = engineId.trim();
    if (normalized == 'whisper-base') {
      return WhisperTranscriptionService.model.id;
    }
    if (normalized.startsWith('deepgram:')) {
      final modelId = normalized.substring('deepgram:'.length).trim();
      if (modelId.isEmpty) {
        throw const FormatException('Deepgram model ID is empty.');
      }
      return 'deepgram:$modelId';
    }
    return normalized;
  }

  Future<String> resolveExecutionEngine() => _engineResolver();

  Future<ProcessingTranscriptionStageResult> run({
    required String projectId,
    String? expectedEngineId,
    void Function(int percent)? onProgress,
    void Function(String stage, int? percent)? onStage,
  }) async {
    final project = await _repository.load(projectId);
    if (project == null) {
      throw StateError('Transcription project does not exist.');
    }

    var pendingWrites = Future<void>.value();
    void reportStage(String stage, int? percent) {
      onStage?.call(stage, percent);
      final progress = percent == null
          ? 0.12
          : (0.12 + 0.20 * percent / 100).clamp(0.12, 0.32).toDouble();
      pendingWrites = pendingWrites.then((_) async {
        try {
          await _repository.saveJobProgressIfRunning(
            projectId,
            stage: stage,
            progress: progress,
          );
        } catch (_) {
          // Progress bookkeeping must not interrupt an active native decode.
        }
      });
    }

    try {
      // A standalone transcription stage may be launched directly from a
      // newly imported project. Promote only prepared jobs; active pipeline
      // jobs keep their current stage, and terminal jobs are never revived.
      await _repository.startJobIfPrepared(
        projectId,
        stage: 'transcribing',
        progress: 0.12,
      );
      final engineId = await resolveExecutionEngine();
      if (expectedEngineId != null && expectedEngineId != engineId) {
        throw StateError(
          'Transcription settings changed after the pipeline fingerprint was created. Resume with the current engine.',
        );
      }
      if (await _jobs.isCancellationRequested(projectId)) {
        throw const ProcessingCancelled();
      }
      final transcript = await _runner(
        project: project,
        engineId: engineId,
        onProgress: onProgress,
        onStage: reportStage,
      );
      await pendingWrites;
      if (await _jobs.isCancellationRequested(projectId)) {
        throw const ProcessingCancelled();
      }
      transcript.validate();
      if (transcript.whisperModelId != transcriptModelIdForEngine(engineId)) {
        throw StateError(
          'Transcription output model identity does not match the selected engine.',
        );
      }
      await _repository.saveTranscript(projectId, transcript);
      return ProcessingTranscriptionStageResult(
        transcript: transcript,
        engineId: engineId,
      );
    } catch (error) {
      await pendingWrites;
      if (error is ProcessingCancelled) {
        await _jobs.cancel(projectId);
        rethrow;
      }
      try {
        await _jobs.fail(projectId, stage: 'transcribing');
      } catch (_) {
        // Preserve the original transcription error.
      }
      rethrow;
    }
  }

  static Future<String> _resolveConfiguredEngine() async {
    final credentials = AiCredentialStore();
    final preference = await credentials.readTaskTool('transcription');
    if (preference == 'deepgram') {
      return 'deepgram:${await credentials.readDeepgramModel()}';
    }
    if (preference == 'whisper') return 'whisper-base';
    final whisper = WhisperTranscriptionService();
    var localAvailable = false;
    try {
      localAvailable = await whisper.hasInstalledModel();
    } finally {
      whisper.close();
    }
    if (localAvailable) return 'whisper-base';
    if (await credentials.hasDeepgramApiKey() &&
        await credentials.hasAudioCloudConsent()) {
      return 'deepgram:${await credentials.readDeepgramModel()}';
    }
    return 'whisper-base';
  }

  static Future<CutawanTranscript> _runConfiguredTranscription({
    required CutawanProject project,
    required String engineId,
    void Function(int percent)? onProgress,
    void Function(String stage, int? percent)? onStage,
  }) async {
    if (engineId.startsWith('deepgram:')) {
      final modelId = engineId.substring('deepgram:'.length).trim();
      final credentials = AiCredentialStore();
      final ready = await credentials.hasDeepgramApiKey() &&
          await credentials.hasAudioCloudConsent();
      if (!ready) {
        throw StateError(
          'Deepgram يحتاج إلى مفتاح محفوظ وموافقة إرسال الصوت من مركز النماذج.',
        );
      }
      if (modelId.isEmpty) {
        throw const FormatException('Deepgram model ID is empty.');
      }
      final deepgram = DeepgramTranscriptionService(credentials: credentials);
      try {
        return await deepgram.transcribeVideo(
          sourceUri: project.source.uri,
          sourceDurationMs: project.source.durationMs,
          modelId: modelId,
          onProgress: onProgress,
          onStage: onStage,
        );
      } finally {
        deepgram.close();
      }
    }
    if (engineId != 'whisper-base') {
      throw FormatException('Unsupported transcription engine: $engineId');
    }
    final whisper = WhisperTranscriptionService();
    try {
      return await whisper.transcribeVideo(
        sourceUri: project.source.uri,
        sourceDurationMs: project.source.durationMs,
        onProgress: onProgress,
        onStage: onStage,
      );
    } finally {
      whisper.close();
    }
  }
}
