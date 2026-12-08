import 'dart:convert';

import '../domain/clip_candidate.dart';
import '../domain/clip_preferences.dart';
import '../domain/project_contract.dart';
import '../domain/transcript_contract.dart';
import 'ai_model_gateway.dart';
import 'ai_model_library_store.dart';
import 'candidate_discovery_service.dart';
import 'local_editorial_annotation_service.dart';
import 'local_project_repository.dart';
import 'processing_discovery_execution_profile.dart';
import 'processing_job_service.dart';
import 'qwen_model_manager.dart';

typedef DiscoveryExecutionProfileLoader =
    Future<Map<String, Object?>> Function();
typedef DeterministicCandidateBuilder =
    CandidateSet Function(CutawanTranscript transcript, ClipPreferences preferences);
typedef DiscoveryAnnotationRunner =
    Future<ProcessingDiscoveryAnnotationResult> Function(CandidateSet candidateSet);

class ProcessingDiscoveryAnnotationResult {
  const ProcessingDiscoveryAnnotationResult({
    required this.candidateSet,
    required this.modelUsedLabel,
  });

  final CandidateSet candidateSet;
  final String modelUsedLabel;
}

class ProcessingDiscoveryStageReceipt {
  const ProcessingDiscoveryStageReceipt({
    required this.fingerprint,
    required this.sourceSha256,
    required this.executionProfileJson,
    required this.candidateCount,
    required this.modelUsedLabel,
    this.annotationWarningType,
  });

  final String fingerprint;
  final String sourceSha256;
  final String executionProfileJson;
  final int candidateCount;
  final String modelUsedLabel;
  final String? annotationWarningType;

  factory ProcessingDiscoveryStageReceipt.fromJson(Map<String, dynamic> json) {
    if (json['schemaVersion'] != 1 ||
        json['fingerprint'] is! String ||
        json['sourceSha256'] is! String ||
        json['executionProfileJson'] is! String ||
        json['candidateCount'] is! num ||
        json['modelUsedLabel'] is! String) {
      throw const FormatException('Discovery receipt is invalid.');
    }
    final fingerprint = json['fingerprint'] as String;
    final sourceSha256 = json['sourceSha256'] as String;
    if (!ProcessingJobService.isSha256(fingerprint) ||
        !ProcessingJobService.isSha256(sourceSha256)) {
      throw const FormatException('Discovery receipt fingerprint is invalid.');
    }
    final warning = json['annotationWarningType'];
    if (warning != null && warning is! String) {
      throw const FormatException('Discovery receipt warning type is invalid.');
    }
    return ProcessingDiscoveryStageReceipt(
      fingerprint: fingerprint,
      sourceSha256: sourceSha256,
      executionProfileJson: json['executionProfileJson'] as String,
      candidateCount: (json['candidateCount'] as num).toInt(),
      modelUsedLabel: json['modelUsedLabel'] as String,
      annotationWarningType: warning as String?,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'schemaVersion': 1,
        'fingerprint': fingerprint,
        'sourceSha256': sourceSha256,
        'executionProfileJson': executionProfileJson,
        'candidateCount': candidateCount,
        'modelUsedLabel': modelUsedLabel,
        'annotationWarningType': annotationWarningType,
        'createdAtUtc': DateTime.now().toUtc().toIso8601String(),
      };
}

/// Process-independent implementation of candidate discovery and optional
/// editorial annotation. It has no BuildContext, Navigator or widget state.
class ProcessingDiscoveryStageService {
  ProcessingDiscoveryStageService({
    required LocalProjectRepository repository,
    ProcessingJobService? jobs,
    DiscoveryExecutionProfileLoader? profileLoader,
    DeterministicCandidateBuilder? candidateBuilder,
    DiscoveryAnnotationRunner? annotationRunner,
  })  : _repository = repository,
        _jobs = jobs ?? ProcessingJobService(repository: repository),
        _profileLoader =
            profileLoader ?? ProcessingDiscoveryExecutionProfile.load,
        _candidateBuilder =
            candidateBuilder ?? const CandidateDiscoveryService().discover,
        _annotationRunner = annotationRunner;

  final LocalProjectRepository _repository;
  final ProcessingJobService _jobs;
  final DiscoveryExecutionProfileLoader _profileLoader;
  final DeterministicCandidateBuilder _candidateBuilder;
  final DiscoveryAnnotationRunner? _annotationRunner;

  static Map<String, Object?> stageConfiguration(
    CutawanProject project,
    Map<String, Object?> executionFingerprint, {
    required String transcriptFingerprint,
  }) =>
      <String, Object?>{
        'requestedClipCount': project.preferences.requestedClipCount,
        'durationMode': project.preferences.durationMode.name,
        'customMinimumSeconds': project.preferences.customMinimumSeconds,
        'customMaximumSeconds': project.preferences.customMaximumSeconds,
        'engine': 'evidence-ranking-qwen-optional-v3-workmanager',
        'executionFingerprint': executionFingerprint,
        'transcriptFingerprint': transcriptFingerprint,
      };

  static String stageFingerprint({
    required ProcessingJobService jobs,
    required CutawanProject project,
    required String sourceSha256,
    required Map<String, Object?> executionFingerprint,
    required String transcriptFingerprint,
  }) =>
      jobs.stageFingerprint(
        sourceSha256: sourceSha256,
        stage: 'discovering',
        configuration: stageConfiguration(
          project,
          executionFingerprint,
          transcriptFingerprint: transcriptFingerprint,
        ),
      );

  Future<ProcessingDiscoveryStageReceipt> run({
    required String projectId,
    required String sourceSha256,
    required String expectedExecutionProfileJson,
  }) async {
    try {
      if (!ProcessingJobService.isSha256(sourceSha256)) {
        throw const FormatException('Discovery source fingerprint is invalid.');
      }
      final project = await _repository.load(projectId);
      if (project == null) {
        throw StateError('Discovery project does not exist.');
      }
      final transcript = await _repository.loadTranscript(projectId);
      if (transcript == null) {
        throw StateError('A persisted transcript is required before discovery.');
      }
      transcript.validate();

      final expectedDecoded = jsonDecode(expectedExecutionProfileJson);
      if (expectedDecoded is! Map<String, dynamic>) {
        throw const FormatException('Discovery execution profile is malformed.');
      }
      final expectedProfile = Map<String, Object?>.from(expectedDecoded);
      final currentProfile = await _profileLoader();
      if (jsonEncode(currentProfile) != jsonEncode(expectedProfile)) {
        throw StateError(
          'Discovery execution settings changed while the background task was queued. Resume the project to rebuild candidates with the current settings.',
        );
      }

      final transcriptFingerprint = _jobs.transcriptFingerprint(
        sourceSha256: sourceSha256,
        transcriptPayload: transcript.toJson(),
      );
      final fingerprint = stageFingerprint(
        jobs: _jobs,
        project: project,
        sourceSha256: sourceSha256,
        executionFingerprint: currentProfile,
        transcriptFingerprint: transcriptFingerprint,
      );
      if (await _jobs.hasCheckpoint(
        projectId,
        stage: 'discovering',
        fingerprint: fingerprint,
      )) {
        final existing = await _repository.loadCandidates(projectId);
        final existingReceipt = await _repository.loadDiscoveryReceipt(projectId);
        if (existing != null &&
            existingReceipt != null &&
            existingReceipt['fingerprint'] == fingerprint &&
            existingReceipt['sourceSha256'] == sourceSha256 &&
            existingReceipt['executionProfileJson'] == expectedExecutionProfileJson) {
          await _jobs.setStage(
            projectId,
            stage: 'discovery_ready_for_resume',
            progress: 0.51,
          );
          return ProcessingDiscoveryStageReceipt.fromJson(existingReceipt);
        }
      }

      await _jobs.setStage(
        projectId,
        stage: 'discovering_background_running',
        progress: 0.44,
      );
      var candidates = _candidateBuilder(transcript, project.preferences);
      String modelUsedLabel = 'deterministic evidence ranking';
      String? warningType;
      try {
        final annotation = await (_annotationRunner ??
            _annotateWithSelectedTool)(candidates);
        candidates = annotation.candidateSet;
        if (annotation.modelUsedLabel.isNotEmpty) {
          modelUsedLabel = annotation.modelUsedLabel;
        }
      } catch (error) {
        // Optional model annotation must never discard deterministic candidates.
        // Persist only the error type, not response bodies, URLs or credentials.
        warningType = error.runtimeType.toString();
      }

      if (await _jobs.isCancellationRequested(projectId)) {
        throw const ProcessingCancelled();
      }
      await _repository.saveCandidates(projectId, candidates);
      final receipt = ProcessingDiscoveryStageReceipt(
        fingerprint: fingerprint,
        sourceSha256: sourceSha256,
        executionProfileJson: expectedExecutionProfileJson,
        candidateCount: candidates.candidates.length,
        modelUsedLabel: modelUsedLabel,
        annotationWarningType: warningType,
      );
      await _repository.saveDiscoveryReceipt(projectId, receipt.toJson());
      await _jobs.saveCheckpoint(
        projectId,
        stage: 'discovering',
        fingerprint: fingerprint,
        artifactPaths: const ['candidates.json'],
      );
      await _jobs.setStage(
        projectId,
        stage: 'discovery_ready_for_resume',
        progress: 0.51,
      );
      return receipt;
    } on ProcessingCancelled {
      await _jobs.cancel(projectId);
      rethrow;
    } catch (error) {
      await _jobs.fail(projectId, stage: 'discovering_background');
      rethrow;
    }
  }

  Future<ProcessingDiscoveryAnnotationResult> _annotateWithSelectedTool(
    CandidateSet candidateSet,
  ) async {
    final credentials = AiCredentialStore();
    final tool = await credentials.readTaskTool('annotation');
    final legacyMode = await credentials.readExecutionMode();
    final modelFile = await QwenModelManager().findInstalled();
    final provider = await credentials.readActiveProvider();
    final modelId = await credentials.readSelectedModel(provider);
    final hasTextConsent = await credentials.hasCloudConsent();
    final providerKeyAvailable = provider == AiProviderId.compatible ||
        await credentials.hasApiKey(provider);
    final modelRecord = modelId == null
        ? null
        : await AiModelLibraryStore().find(provider, modelId);
    final modelCapabilities = modelRecord?.model;
    final textTaskCompatible =
        modelCapabilities?.supportsTask(AiModelTask.textAnnotation) == true &&
            modelCapabilities?.textCompletionVerified == true;
    final cloudReady = hasTextConsent &&
        providerKeyAvailable &&
        modelId != null &&
        modelId.isNotEmpty &&
        textTaskCompatible;
    final useCloud = tool == 'cloud' ||
        (tool == 'auto' && cloudReady && (legacyMode == 'remote' || modelFile == null));
    final useLocal = tool == 'qwen' || (tool == 'auto' && !useCloud && modelFile != null);

    if (useCloud) {
      if (!cloudReady) {
        throw StateError(
          'Cloud annotation needs a saved, text-verified model and explicit text consent.',
        );
      }
      final gateway = AiModelGateway(credentials: credentials);
      try {
        final prompt =
            LocalEditorialAnnotationService.buildAnnotationPrompt(candidateSet);
        final raw = await gateway.complete(
          provider,
          modelId: modelId,
          prompt: prompt,
          maxTokens: 1100,
          requiredTask: AiModelTask.textAnnotation,
          modelCapabilities: modelCapabilities,
        );
        final annotated =
            LocalEditorialAnnotationService.applyJsonAnnotations(candidateSet, raw);
        final label = annotated.candidates.any((item) => item.modelAnnotated)
            ? 'cloud model $modelId'
            : '';
        return ProcessingDiscoveryAnnotationResult(
          candidateSet: annotated,
          modelUsedLabel: label,
        );
      } finally {
        gateway.close();
      }
    }
    if (useLocal) {
      if (modelFile == null) {
        throw StateError('The selected local Qwen model is not installed.');
      }
      final annotated = await const LocalEditorialAnnotationService().annotate(
        candidateSet,
        modelPath: modelFile.path,
      );
      return ProcessingDiscoveryAnnotationResult(
        candidateSet: annotated,
        modelUsedLabel: annotated.candidates.any((item) => item.modelAnnotated)
            ? 'Qwen local model'
            : '',
      );
    }
    return ProcessingDiscoveryAnnotationResult(
      candidateSet: candidateSet,
      modelUsedLabel: '',
    );
  }
}
