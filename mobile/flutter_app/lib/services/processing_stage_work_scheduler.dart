import 'dart:io';

import 'package:cutawan_media_bridge/cutawan_media_bridge.dart';
import 'package:flutter/services.dart';
import 'package:workmanager/workmanager.dart';

import '../domain/project_contract.dart';
import '../domain/reframe_contract.dart';
import 'android_audio_extractor.dart';
import 'android_video_picker.dart';
import 'local_project_repository.dart';
import 'processing_discovery_work_scheduler.dart';
import 'processing_job_service.dart';
import 'processing_reframe_stage_service.dart';
import 'processing_transcription_stage_service.dart';

typedef ProcessingStageWorkProgress = void Function(
  String stage,
  double progress,
);

/// Project-scoped, durable WorkManager stages for media analysis.
class ProcessingStageWorkScheduler {
  const ProcessingStageWorkScheduler();

  static const transcriptionTaskName = 'cutawan.processing.transcribe.v1';
  static const reframeTaskName = 'cutawan.processing.reframe.v1';
  static const mediaBridgeSmokeTaskName = 'cutawan.media_bridge.smoke.v1';

  static const _transcriptionNotificationId = 24109;
  static const _reframeNotificationId = 24110;

  static String transcriptionWorkName(String projectId) =>
      _uniqueName('transcription', projectId);

  static String reframeWorkName(String projectId) =>
      _uniqueName('reframe', projectId);

  static String _uniqueName(String stage, String projectId) {
    if (!RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(projectId)) {
      throw const FormatException('Background processing project ID is invalid.');
    }
    return 'cutawan-$stage-$projectId';
  }

  Future<ProcessingTranscriptionStageResult> scheduleTranscriptionAndWait({
    required LocalProjectRepository repository,
    required String projectId,
    required String sourceSha256,
    required String expectedEngineId,
    ProcessingStageWorkProgress? onProgress,
  }) async {
    if (!Platform.isAndroid) {
      throw UnsupportedError('Durable transcription is currently Android-only.');
    }
    _validateSourceSha(sourceSha256);
    _validateEngineId(expectedEngineId);

    final jobs = ProcessingJobService(repository: repository);
    final stageFingerprint = jobs.stageFingerprint(
      sourceSha256: sourceSha256,
      stage: 'transcribing',
      configuration: '${expectedEngineId.trim()}-word-timestamps-v1',
    );
    final savedTranscript = await repository.loadTranscript(projectId);
    if (savedTranscript != null &&
        await jobs.hasCheckpoint(
          projectId,
          stage: 'transcribing',
          fingerprint: stageFingerprint,
        )) {
      savedTranscript.validate();
      if (!savedTranscript.wordTimingReliable) {
        throw StateError('The saved transcription checkpoint has unreliable word timings.');
      }
      return ProcessingTranscriptionStageResult(
        transcript: savedTranscript,
        engineId: expectedEngineId,
      );
    }

    final project = await repository.load(projectId);
    if (project == null) {
      throw StateError('Cannot schedule transcription for a missing project.');
    }
    final workName = transcriptionWorkName(projectId);
    await repository.saveJobState(
      projectId,
      status: ProjectJobStatus.running,
      stage: 'transcribing_background_queued',
      progress: 0.12,
      cancelRequested: false,
    );

    final existing = await Workmanager().getWorkInfo(workName);
    final active = existing?.state == WorkState.scheduled ||
        existing?.state == WorkState.running;
    await Workmanager().registerOneOffTask(
      workName,
      transcriptionTaskName,
      inputData: <String, dynamic>{
        'projectId': projectId,
        'sourceSha256': sourceSha256,
        'expectedEngineId': expectedEngineId,
      },
      existingWorkPolicy:
          active ? ExistingWorkPolicy.keep : ExistingWorkPolicy.replace,
      tag: 'cutawan-transcription-$projectId',
      constraints: expectedEngineId.startsWith('deepgram:')
          ? Constraints(networkType: NetworkType.connected)
          : null,
      foregroundServiceConfig: ForegroundServiceConfig(
        notificationTitle: 'CUTAWAN',
        notificationText: 'Transcribing video audio in the background',
        notificationChannelId: 'cutawan_transcription',
        notificationChannelName: 'CUTAWAN background processing',
        notificationId: _transcriptionNotificationId,
        foregroundServiceType: ForegroundServiceType.dataSync,
      ),
    );

    await _waitForTask(
      repository: repository,
      projectId: projectId,
      workName: workName,
      stageLabel: 'transcription',
      initialProgress: 0.12,
      onProgress: onProgress,
    );

    final transcript = await repository.loadTranscript(projectId);
    if (transcript == null || !transcript.wordTimingReliable) {
      throw StateError(
        'Background transcription completed without reliable word timings.',
      );
    }
    transcript.validate();
    if (!await jobs.hasCheckpoint(
      projectId,
      stage: 'transcribing',
      fingerprint: stageFingerprint,
    )) {
      throw StateError(
        'Background transcription completed without its durable checkpoint.',
      );
    }
    return ProcessingTranscriptionStageResult(
      transcript: transcript,
      engineId: expectedEngineId,
    );
  }

  Future<ReframePlan> scheduleReframeAndWait({
    required LocalProjectRepository repository,
    required String projectId,
    required String sourceSha256,
    ProcessingStageWorkProgress? onProgress,
  }) async {
    if (!Platform.isAndroid) {
      throw UnsupportedError('Durable reframe analysis is currently Android-only.');
    }
    _validateSourceSha(sourceSha256);
    final project = await repository.load(projectId);
    if (project == null) {
      throw StateError('Cannot schedule reframe analysis for a missing project.');
    }

    final jobs = ProcessingJobService(repository: repository);
    final fingerprint = jobs.stageFingerprint(
      sourceSha256: sourceSha256,
      stage: 'reframing',
      configuration: reframeStageConfiguration(project),
    );
    final savedPlan = await repository.loadReframePlan(projectId);
    if (savedPlan != null &&
        await jobs.hasCheckpoint(
          projectId,
          stage: 'reframing',
          fingerprint: fingerprint,
        )) {
      savedPlan.validate();
      return savedPlan;
    }

    final workName = reframeWorkName(projectId);
    await repository.saveJobState(
      projectId,
      status: ProjectJobStatus.running,
      stage: 'reframing_background_queued',
      progress: 0.53,
      cancelRequested: false,
    );
    final existing = await Workmanager().getWorkInfo(workName);
    final active = existing?.state == WorkState.scheduled ||
        existing?.state == WorkState.running;
    await Workmanager().registerOneOffTask(
      workName,
      reframeTaskName,
      inputData: <String, dynamic>{
        'projectId': projectId,
        'sourceSha256': sourceSha256,
      },
      existingWorkPolicy:
          active ? ExistingWorkPolicy.keep : ExistingWorkPolicy.replace,
      tag: 'cutawan-reframe-$projectId',
      foregroundServiceConfig: ForegroundServiceConfig(
        notificationTitle: 'CUTAWAN',
        notificationText: 'Analyzing video framing in the background',
        notificationChannelId: 'cutawan_reframe',
        notificationChannelName: 'CUTAWAN background processing',
        notificationId: _reframeNotificationId,
        foregroundServiceType: ForegroundServiceType.dataSync,
      ),
    );

    await _waitForTask(
      repository: repository,
      projectId: projectId,
      workName: workName,
      stageLabel: 'reframe analysis',
      initialProgress: 0.53,
      onProgress: onProgress,
    );

    final plan = await repository.loadReframePlan(projectId);
    if (plan == null) {
      throw StateError('Background reframe analysis completed without a durable plan.');
    }
    plan.validate();
    if (!await jobs.hasCheckpoint(
      projectId,
      stage: 'reframing',
      fingerprint: fingerprint,
    )) {
      throw StateError(
        'Background reframe analysis completed without its durable checkpoint.',
      );
    }
    return plan;
  }

  static Map<String, Object?> reframeStageConfiguration(
    CutawanProject project,
  ) =>
      <String, Object?>{
        'aspectRatio': project.preferences.aspectRatio.name,
        'speakerTrackingEnabled': project.preferences.speakerTrackingEnabled,
        'engine': 'conservative-frame-reframe-v1',
      };

  Future<void> _waitForTask({
    required LocalProjectRepository repository,
    required String projectId,
    required String workName,
    required String stageLabel,
    required double initialProgress,
    ProcessingStageWorkProgress? onProgress,
  }) async {
    var missingStateReads = 0;
    while (true) {
      final info = await Workmanager().getWorkInfo(workName);
      if (info == null) {
        missingStateReads++;
        if (missingStateReads > 30) {
          throw StateError(
            'Android WorkManager did not expose the scheduled $stageLabel task.',
          );
        }
        await Future<void>.delayed(const Duration(milliseconds: 400));
        continue;
      }
      missingStateReads = 0;
      switch (info.state) {
        case WorkState.scheduled:
        case WorkState.running:
          final current = await repository.load(projectId);
          onProgress?.call(
            current?.job.stage ?? '${stageLabel}_background_running',
            (current?.job.progress ?? initialProgress)
                .clamp(initialProgress, 0.99)
                .toDouble(),
          );
          await Future<void>.delayed(const Duration(milliseconds: 700));
          break;
        case WorkState.succeeded:
          return;
        case WorkState.failed:
          final failed = await repository.load(projectId);
          throw StateError(
            'Background $stageLabel failed (${failed?.job.stage ?? 'unknown stage'}).',
          );
        case WorkState.cancelled:
          throw const ProcessingCancelled();
      }
    }
  }

  Future<ProcessingBackgroundWorkState?> transcriptionStateForProject(
    String projectId,
  ) =>
      _stateForWork(transcriptionWorkName(projectId));

  Future<ProcessingBackgroundWorkState?> reframeStateForProject(
    String projectId,
  ) =>
      _stateForWork(reframeWorkName(projectId));

  Future<ProcessingBackgroundWorkState?> _stateForWork(String workName) async {
    if (!Platform.isAndroid) return null;
    try {
      final info = await Workmanager().getWorkInfo(workName);
      if (info == null) return null;
      return switch (info.state) {
        WorkState.scheduled => ProcessingBackgroundWorkState.scheduled,
        WorkState.running => ProcessingBackgroundWorkState.running,
        WorkState.succeeded => ProcessingBackgroundWorkState.succeeded,
        WorkState.failed => ProcessingBackgroundWorkState.failed,
        WorkState.cancelled => ProcessingBackgroundWorkState.cancelled,
      };
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on UnsupportedError {
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<bool> cancelForProject(String projectId) async {
    if (!Platform.isAndroid ||
        !RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(projectId)) {
      return false;
    }
    var cancelled = false;
    for (final workName in <String>[
      transcriptionWorkName(projectId),
      reframeWorkName(projectId),
    ]) {
      final state = await _stateForWork(workName);
      if (state != ProcessingBackgroundWorkState.scheduled &&
          state != ProcessingBackgroundWorkState.running) {
        continue;
      }
      try {
        await Workmanager().cancelByUniqueName(workName);
        cancelled = true;
      } on MissingPluginException {
        // The durable project cancellation flag remains authoritative.
      } on PlatformException {
        // The durable project cancellation flag remains authoritative.
      } on UnsupportedError {
        // The durable project cancellation flag remains authoritative.
      }
    }
    return cancelled;
  }

  static Future<void> executeTranscriptionTask(
    Map<String, dynamic>? inputData,
  ) async {
    final data = _validateInput(inputData, requireEngine: true);
    final projectId = data['projectId'] as String;
    final sourceSha256 = data['sourceSha256'] as String;
    final engineId = data['expectedEngineId'] as String;
    final repository = LocalProjectRepository();
    final jobs = ProcessingJobService(repository: repository);

    try {
      final project = await repository.load(projectId);
      if (project == null) {
        throw StateError('Background transcription project no longer exists.');
      }
      final currentSourceSha = await jobs.fingerprintSource(project);
      if (currentSourceSha != sourceSha256) {
        throw StateError('The project source changed while transcription was queued.');
      }
      await jobs.setStage(
        projectId,
        stage: 'transcribing_background_running',
        progress: 0.12,
      );
      final result = await ProcessingTranscriptionStageService(
        repository: repository,
        jobs: jobs,
      ).run(
        projectId: projectId,
        expectedEngineId: engineId,
      );
      result.transcript.validate();
      if (!result.transcript.wordTimingReliable || result.engineId != engineId) {
        throw StateError(
          'Background transcription did not produce the requested reliable engine result.',
        );
      }
      final fingerprint = jobs.stageFingerprint(
        sourceSha256: sourceSha256,
        stage: 'transcribing',
        configuration: '${engineId.trim()}-word-timestamps-v1',
      );
      await jobs.saveCheckpoint(
        projectId,
        stage: 'transcribing',
        fingerprint: fingerprint,
        artifactPaths: const ['transcript.json'],
      );
      await repository.saveJobState(
        projectId,
        status: ProjectJobStatus.running,
        stage: 'transcription_ready_for_resume',
        progress: 0.32,
        cancelRequested: false,
      );
    } on ProcessingCancelled {
      await jobs.cancel(projectId);
      rethrow;
    } catch (_) {
      await jobs.fail(projectId, stage: 'transcribing_background');
      rethrow;
    }
  }

  static Future<void> executeReframeTask(
    Map<String, dynamic>? inputData,
  ) async {
    final data = _validateInput(inputData, requireEngine: false);
    final projectId = data['projectId'] as String;
    final sourceSha256 = data['sourceSha256'] as String;
    final repository = LocalProjectRepository();
    final jobs = ProcessingJobService(repository: repository);

    try {
      final project = await repository.load(projectId);
      if (project == null) {
        throw StateError('Background reframe project no longer exists.');
      }
      final currentSourceSha = await jobs.fingerprintSource(project);
      if (currentSourceSha != sourceSha256) {
        throw StateError('The project source changed while reframe analysis was queued.');
      }
      await jobs.setStage(
        projectId,
        stage: 'reframing_background_running',
        progress: 0.53,
      );
      final plan = await ProcessingReframeStageService(
        repository: repository,
        jobs: jobs,
      ).run(projectId: projectId);
      plan.validate();
      final fingerprint = jobs.stageFingerprint(
        sourceSha256: sourceSha256,
        stage: 'reframing',
        configuration: reframeStageConfiguration(project),
      );
      await jobs.saveCheckpoint(
        projectId,
        stage: 'reframing',
        fingerprint: fingerprint,
        artifactPaths: const ['reframe.json'],
      );
      await repository.saveJobState(
        projectId,
        status: ProjectJobStatus.running,
        stage: 'reframing_ready_for_resume',
        progress: 0.58,
        cancelRequested: false,
      );
    } on ProcessingCancelled {
      await jobs.cancel(projectId);
      rethrow;
    } catch (_) {
      await jobs.fail(projectId, stage: 'reframing_background');
      rethrow;
    }
  }

  /// Emulator-only operation test for the real FlutterPlugin in a headless
  /// WorkManager engine. It is never scheduled by the product UI.
  static Future<void> executeMediaBridgeSmokeTask(
    Map<String, dynamic>? inputData,
  ) async {
    final data = _validateInput(inputData, requireEngine: false);
    final projectId = data['projectId'] as String;
    final sourceSha256 = data['sourceSha256'] as String;
    final repository = LocalProjectRepository();
    final jobs = ProcessingJobService(repository: repository);
    final project = await repository.load(projectId);
    if (project == null) {
      throw StateError('Media bridge smoke-test project does not exist.');
    }

    File? extractedWav;
    var phase = 'registration';

    Future<void> markPhase(String value, double progress) async {
      phase = value;
      await repository.saveJobState(
        projectId,
        status: ProjectJobStatus.running,
        stage: 'headless_media_bridge_$phase',
        progress: progress,
        cancelRequested: false,
      );
    }

    try {
      await markPhase('registration', 0.10);
      final registration = await CutawanMediaBridge.verifyRegistration();
      if (registration['registered'] != true) {
        throw StateError('Media bridge is not registered in the WorkManager engine.');
      }

      await markPhase('inspection', 0.25);
      final inspected = await AndroidVideoPicker.inspectVideo(project.source.uri);
      if ((inspected.durationMs - project.source.durationMs).abs() > 1000 ||
          inspected.width <= 0 ||
          inspected.height <= 0) {
        throw StateError('Headless media inspection returned inconsistent metadata.');
      }

      await markPhase('fingerprint', 0.40);
      final fingerprint = await AndroidVideoPicker.fingerprintVideo(project.source.uri);
      if (fingerprint != sourceSha256) {
        throw StateError('Headless source fingerprint does not match the project.');
      }

      await markPhase('audio_extraction', 0.60);
      final audio = await AndroidAudioExtractor().extract(project.source.uri);
      extractedWav = audio.wavFile;
      if (!await extractedWav.exists() || await extractedWav.length() < 44) {
        throw StateError('Headless audio extraction did not create a valid WAV file.');
      }

      await markPhase('reframe_analysis', 0.80);
      final plan = await ProcessingReframeStageService(
        repository: repository,
        jobs: jobs,
      ).run(projectId: projectId);
      plan.validate();
      await repository.saveJobState(
        projectId,
        status: ProjectJobStatus.prepared,
        stage: 'headless_media_bridge_verified',
        progress: 0.99,
        cancelRequested: false,
      );
    } catch (error) {
      final detail = '${error.runtimeType}_${error.toString()}'
          .replaceAll(RegExp(r'[^A-Za-z0-9_.:-]'), '_');
      final safeDetail = detail.length > 96 ? detail.substring(0, 96) : detail;
      try {
        await repository.saveJobState(
          projectId,
          status: ProjectJobStatus.failed,
          stage: 'headless_media_bridge_failed_${phase}_$safeDetail',
          progress: project.job.progress,
          cancelRequested: false,
        );
      } catch (_) {
        // Preserve the original worker failure if its diagnostic cannot persist.
      }
      rethrow;
    } finally {
      if (extractedWav != null && await extractedWav.exists()) {
        await extractedWav.delete();
      }
    }
  }

  static Map<String, dynamic> _validateInput(
    Map<String, dynamic>? inputData, {
    required bool requireEngine,
  }) {
    final projectId = inputData?['projectId'];
    final sourceSha256 = inputData?['sourceSha256'];
    final engineId = inputData?['expectedEngineId'];
    if (projectId is! String ||
        !RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(projectId) ||
        sourceSha256 is! String ||
        !ProcessingJobService.isSha256(sourceSha256) ||
        (requireEngine &&
            (engineId is! String ||
                engineId.isEmpty ||
                engineId.length > 256 ||
                !RegExp(r'^[A-Za-z0-9_.:-]+$').hasMatch(engineId))) ||
        (!requireEngine && engineId != null)) {
      throw const FormatException('Background media-stage input is malformed.');
    }
    return Map<String, dynamic>.from(inputData!);
  }

  static void _validateSourceSha(String sourceSha256) {
    if (!ProcessingJobService.isSha256(sourceSha256)) {
      throw const FormatException('Background media-stage source SHA-256 is invalid.');
    }
  }

  static void _validateEngineId(String engineId) {
    if (engineId.isEmpty ||
        engineId.length > 256 ||
        !RegExp(r'^[A-Za-z0-9_.:-]+$').hasMatch(engineId)) {
      throw const FormatException('Background transcription engine ID is invalid.');
    }
  }
}
