import 'dart:convert';

import 'processing_cancellation.dart';
export 'processing_cancellation.dart';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:workmanager/workmanager.dart';

import '../domain/project_contract.dart';
import 'android_video_picker.dart';
import 'local_project_repository.dart';
import 'processing_discovery_work_scheduler.dart';

class ProcessingJobService {
  ProcessingJobService({
    required LocalProjectRepository repository,
    Future<String> Function(String uri)? fingerprintVideo,
    Future<bool> Function(String projectId)? hasActiveBackgroundRender,
    Future<ProcessingBackgroundWorkState?> Function(String projectId)?
        backgroundDiscoveryState,
  })  : _repository = repository,
        _fingerprintVideo =
            fingerprintVideo ?? AndroidVideoPicker.fingerprintVideo,
        _hasActiveBackgroundRender =
            hasActiveBackgroundRender ?? _queryActiveBackgroundRender,
        _backgroundDiscoveryState = backgroundDiscoveryState ??
            const ProcessingDiscoveryWorkScheduler().stateForProject;

  final LocalProjectRepository _repository;
  final Future<String> Function(String uri) _fingerprintVideo;
  final Future<bool> Function(String projectId) _hasActiveBackgroundRender;
  final Future<ProcessingBackgroundWorkState?> Function(String projectId)
      _backgroundDiscoveryState;

  static const MethodChannel _backgroundRenderChannel =
      MethodChannel('com.cutawan.mobile/media');

  static Future<ProcessingBackgroundWorkState?> _queryBackgroundStageWork(
    String uniqueName,
  ) async {
    try {
      final info = await Workmanager().getWorkInfo(uniqueName);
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
    }
  }

  static Future<bool> _queryActiveBackgroundRender(String projectId) async {
    try {
      return await _backgroundRenderChannel.invokeMethod<bool>(
            'hasActiveBackgroundRender',
            <String, Object?>{'projectId': projectId},
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Cancels queued/running WorkManager renders associated with one project.
  /// Returns false when the native bridge is unavailable or rejects the request.
  static Future<bool> cancelBackgroundRenderForProject(String projectId) async {
    if (!RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(projectId)) {
      return false;
    }
    try {
      return await _backgroundRenderChannel.invokeMethod<bool>(
            'cancelBackgroundRenderForProject',
            <String, Object?>{'projectId': projectId},
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
  static bool isSha256(String value) {
    if (value.length != 64) return false;
    for (final unit in value.codeUnits) {
      final valid = (unit >= 48 && unit <= 57) || (unit >= 97 && unit <= 102);
      if (!valid) return false;
    }
    return true;
  }

  Future<String> fingerprintSource(CutawanProject project) =>
      _fingerprintVideo(project.source.uri);

  String stageFingerprint({
    required String sourceSha256,
    required String stage,
    Object? configuration,
  }) {
    final payload = <String, Object?>{
      'pipelineVersion': 'cutawan-pipeline-v1',
      'stage': stage,
      'sourceSha256': sourceSha256,
      'configuration': configuration,
    };
    return sha256.convert(utf8.encode(jsonEncode(payload))).toString();
  }

  /// Fingerprints a persisted transcript so downstream stages cannot reuse
  /// checkpoints produced from different words, timings, or evidence.
  String transcriptFingerprint({
    required String sourceSha256,
    required Map<String, Object?> transcriptPayload,
  }) =>
      stageFingerprint(
        sourceSha256: sourceSha256,
        stage: 'transcript_content',
        configuration: transcriptPayload,
      );

  Future<bool> isCancellationRequested(String projectId) async {
    final project = await _repository.load(projectId);
    return project == null ||
        project.job.cancelRequested ||
        project.job.status == ProjectJobStatus.cancelled;
  }

  Future<void> begin(String projectId) async {
    await _repository.saveJobState(
      projectId,
      status: ProjectJobStatus.running,
      stage: 'queued',
      progress: 0,
      cancelRequested: false,
    );
  }

  Future<void> setStage(
    String projectId, {
    required String stage,
    required double progress,
  }) async {
    if (await isCancellationRequested(projectId)) {
      throw const ProcessingCancelled();
    }
    await _repository.saveJobState(
      projectId,
      status: ProjectJobStatus.running,
      stage: stage,
      progress: progress.clamp(0.0, 0.99).toDouble(),
    );
  }

  Future<void> saveCheckpoint(
    String projectId, {
    required String stage,
    required String fingerprint,
    required List<String> artifactPaths,
  }) =>
      _repository.saveStageCheckpoint(
        projectId,
        stage: stage,
        fingerprint: fingerprint,
        artifactPaths: artifactPaths,
      );

  Future<bool> hasCheckpoint(
    String projectId, {
    required String stage,
    required String fingerprint,
  }) =>
      _repository.hasValidStageCheckpoint(
        projectId,
        stage: stage,
        fingerprint: fingerprint,
      );

  Future<void> complete(String projectId) async {
    await _repository.saveJobState(
      projectId,
      status: ProjectJobStatus.completed,
      stage: 'complete',
      progress: 1,
      cancelRequested: false,
    );
  }

  Future<void> cancel(String projectId) async {
    await _repository.saveJobState(
      projectId,
      status: ProjectJobStatus.cancelled,
      stage: 'cancelled',
      cancelRequested: true,
    );
  }

  Future<void> fail(String projectId, {required String stage}) async {
    final project = await _repository.load(projectId);
    if (project == null) return;
    await _repository.saveJobState(
      projectId,
      status: ProjectJobStatus.failed,
      stage: 'failed_$stage',
      cancelRequested: false,
    );
  }

  Future<void> recoverInterruptedJobs() async {
    final projects = await _repository.listProjects();
    for (final project in projects) {
      if (project.job.status != ProjectJobStatus.running) continue;
      // A durable WorkManager worker may still be queued/running even though
      // the Flutter Activity/process that started it has been destroyed.
      final backgroundWorkIsActive =
          await _hasActiveBackgroundRender(project.id);
      final transcriptionState = await _queryBackgroundStageWork(
        'cutawan-transcription-${project.id}',
      );
      final reframeState = await _queryBackgroundStageWork(
        'cutawan-reframe-${project.id}',
      );
      final pipelineState = await _queryBackgroundStageWork(
        'cutawan-pipeline-${project.id}',
      );
      if (backgroundWorkIsActive ||
          transcriptionState == ProcessingBackgroundWorkState.scheduled ||
          transcriptionState == ProcessingBackgroundWorkState.running ||
          reframeState == ProcessingBackgroundWorkState.scheduled ||
          reframeState == ProcessingBackgroundWorkState.running ||
          pipelineState == ProcessingBackgroundWorkState.scheduled ||
          pipelineState == ProcessingBackgroundWorkState.running) {
        continue;
      }

      final stage = project.job.stage.trim();
      if (pipelineState == ProcessingBackgroundWorkState.cancelled) {
        await _repository.saveJobState(
          project.id,
          status: ProjectJobStatus.cancelled,
          stage: 'cancelled_pipeline_workmanager',
          cancelRequested: true,
        );
        continue;
      }
      if (pipelineState == ProcessingBackgroundWorkState.failed) {
        await _repository.saveJobState(
          project.id,
          status: ProjectJobStatus.failed,
          stage: 'failed_pipeline_workmanager',
          cancelRequested: false,
        );
        continue;
      }
      if (pipelineState == ProcessingBackgroundWorkState.succeeded) {
        await _repository.saveJobState(
          project.id,
          status: ProjectJobStatus.failed,
          stage: 'pipeline_worker_succeeded_without_terminal_state',
          cancelRequested: false,
        );
        continue;
      }
      final transcriptionWorkerStage =
          stage.startsWith('transcribing_background_') ||
              stage.startsWith('extracting_') ||
              stage == 'measuring_audio' ||
              stage == 'uploading_audio' ||
              stage == 'transcribing_audio' ||
              stage == 'transcribing' ||
              stage == 'transcription_ready_for_resume';
      if (transcriptionWorkerStage) {
        if (stage == 'transcription_ready_for_resume' ||
            transcriptionState == ProcessingBackgroundWorkState.succeeded) {
          final transcript = await _repository.loadTranscript(project.id);
          if (transcript != null && transcript.wordTimingReliable) {
            transcript.validate();
            await _repository.saveJobState(
              project.id,
              status: ProjectJobStatus.prepared,
              stage: 'transcription_completed_resume_ready',
              progress: 0.32,
              cancelRequested: false,
            );
            continue;
          }
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.failed,
            stage: 'failed_missing_transcription_artifact',
            cancelRequested: false,
          );
          continue;
        }
        if (transcriptionState == ProcessingBackgroundWorkState.cancelled) {
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.cancelled,
            stage: 'cancelled_transcribing_background',
            cancelRequested: true,
          );
          continue;
        }
        if (transcriptionState == ProcessingBackgroundWorkState.failed) {
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.failed,
            stage: 'failed_transcribing_background',
            cancelRequested: false,
          );
          continue;
        }
      }

      final reframeWorkerStage =
          stage.startsWith('reframing_background_') ||
              stage == 'reframing_ready_for_resume';
      if (reframeWorkerStage) {
        if (stage == 'reframing_ready_for_resume' ||
            reframeState == ProcessingBackgroundWorkState.succeeded) {
          final plan = await _repository.loadReframePlan(project.id);
          if (plan != null) {
            plan.validate();
            await _repository.saveJobState(
              project.id,
              status: ProjectJobStatus.prepared,
              stage: 'reframe_completed_resume_ready',
              progress: 0.58,
              cancelRequested: false,
            );
            continue;
          }
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.failed,
            stage: 'failed_missing_reframe_artifact',
            cancelRequested: false,
          );
          continue;
        }
        if (reframeState == ProcessingBackgroundWorkState.cancelled) {
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.cancelled,
            stage: 'cancelled_reframing_background',
            cancelRequested: true,
          );
          continue;
        }
        if (reframeState == ProcessingBackgroundWorkState.failed) {
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.failed,
            stage: 'failed_reframing_background',
            cancelRequested: false,
          );
          continue;
        }
      }
      final isDiscoveryWorkerStage =
          stage.startsWith('discovering_background_') ||
              stage == 'discovery_ready_for_resume';
      if (isDiscoveryWorkerStage) {
        final discoveryState = await _backgroundDiscoveryState(project.id);
        if (discoveryState == ProcessingBackgroundWorkState.scheduled ||
            discoveryState == ProcessingBackgroundWorkState.running) {
          continue;
        }
        if (stage == 'discovery_ready_for_resume' ||
            discoveryState == ProcessingBackgroundWorkState.succeeded) {
          final receipt = await _repository.loadDiscoveryReceipt(project.id);
          final candidates = await _repository.loadCandidates(project.id);
          if (receipt != null && candidates != null &&
              receipt['candidateCount'] == candidates.candidates.length) {
            await _repository.saveJobState(
              project.id,
              status: ProjectJobStatus.prepared,
              stage: 'discovery_completed_resume_ready',
              progress: 0.51,
              cancelRequested: false,
            );
            continue;
          }
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.failed,
            stage: 'failed_missing_discovery_artifacts',
            cancelRequested: false,
          );
          continue;
        }
        if (discoveryState == ProcessingBackgroundWorkState.cancelled) {
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.cancelled,
            stage: 'cancelled_discovering_background',
            cancelRequested: true,
          );
          continue;
        }
        if (discoveryState == ProcessingBackgroundWorkState.failed) {
          await _repository.saveJobState(
            project.id,
            status: ProjectJobStatus.failed,
            stage: 'failed_discovering_background',
            cancelRequested: false,
          );
          continue;
        }
      }
      final interruptedStage = project.job.stage.trim();
      final safeStage = interruptedStage.isEmpty
          ? 'unknown'
          : interruptedStage.replaceAll(RegExp(r'[^A-Za-z0-9_.:-]'), '_').substring(
              0,
              interruptedStage.length > 96 ? 96 : interruptedStage.length,
            );
      await _repository.saveJobState(
        project.id,
        status: ProjectJobStatus.failed,
        stage: 'interrupted_after_process_death:$safeStage',
        cancelRequested: false,
      );
    }
  }
}
