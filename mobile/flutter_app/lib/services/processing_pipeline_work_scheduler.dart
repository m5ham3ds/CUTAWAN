import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:workmanager/workmanager.dart';
import 'package:flutter/services.dart';

import '../domain/project_contract.dart';
import 'android_video_picker.dart';
import 'local_project_repository.dart';
import 'processing_discovery_stage_service.dart';
import 'processing_discovery_work_scheduler.dart';
import 'processing_job_service.dart';
import 'processing_pipeline_service.dart';
import 'processing_reframe_stage_service.dart';
import 'processing_stage_work_scheduler.dart';
import 'processing_transcription_stage_service.dart';
import 'video_export_service.dart';

typedef ProcessingPipelineWorkProgress = void Function(
  String stage,
  double progress,
);

/// One durable WorkManager coordinator for the complete pre-render analysis
/// path. The native Media3 render worker remains the durable rendering owner.
class ProcessingPipelineWorkScheduler {
  const ProcessingPipelineWorkScheduler();

  static const taskName = 'cutawan.processing.pipeline.v1';
  static const _foregroundNotificationId = 24111;
  static const _maximumExecutionProfileBytes = 7000;

  static String uniqueWorkName(String projectId) {
    if (!RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(projectId)) {
      throw const FormatException('Pipeline project ID is invalid.');
    }
    return 'cutawan-pipeline-$projectId';
  }

  /// WorkManager receives only non-secret configuration and stable identities.
  /// Provider keys, consent secrets and raw provider endpoints are read again
  /// from secure storage by the headless stage services.
  static Map<String, dynamic> buildInputData({
    required String projectId,
    required String sourceSha256,
    required String expectedEngineId,
    required Map<String, Object?> discoveryExecutionProfile,
    String? onlyClipId,
  }) {
    uniqueWorkName(projectId);
    if (!ProcessingJobService.isSha256(sourceSha256)) {
      throw const FormatException('Pipeline source SHA-256 is invalid.');
    }
    if (expectedEngineId.isEmpty ||
        expectedEngineId.length > 256 ||
        !RegExp(r'^[A-Za-z0-9_.:-]+$').hasMatch(expectedEngineId)) {
      throw const FormatException('Pipeline transcription engine is invalid.');
    }

    if (onlyClipId != null &&
        !RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(onlyClipId)) {
      throw const FormatException('Pipeline target clip ID is invalid.');
    }
    final profileJson = jsonEncode(discoveryExecutionProfile);
    if (utf8.encode(profileJson).length > _maximumExecutionProfileBytes) {
      throw const FormatException(
        'Pipeline execution profile exceeds the safe WorkManager input limit.',
      );
    }
    final decoded = jsonDecode(profileJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Pipeline execution profile must be a JSON object.');
    }

    return <String, dynamic>{
      'projectId': projectId,
      'sourceSha256': sourceSha256,
      'expectedEngineId': expectedEngineId,
      'discoveryExecutionProfileJson': profileJson,
      ...?onlyClipId == null ? null : <String, dynamic>{'onlyClipId': onlyClipId},
    };
  }

  Future<ProcessingPipelineResult> scheduleAndWait({
    required LocalProjectRepository repository,
    required String projectId,
    required String sourceSha256,
    required String expectedEngineId,
    required Map<String, Object?> discoveryExecutionProfile,
    String? onlyClipId,
    ProcessingPipelineWorkProgress? onProgress,
  }) async {
    if (!Platform.isAndroid) {
      throw UnsupportedError(
        'Durable pre-render pipeline coordination is currently Android-only.',
      );
    }
    final inputData = buildInputData(
      projectId: projectId,
      sourceSha256: sourceSha256,
      expectedEngineId: expectedEngineId,
      discoveryExecutionProfile: discoveryExecutionProfile,
      onlyClipId: onlyClipId,
    );
    if (await repository.load(projectId) == null) {
      throw StateError('Cannot schedule a pipeline for a missing project.');
    }

    final workName = uniqueWorkName(projectId);
    final existing = await Workmanager().getWorkInfo(workName);
    final active = existing?.state == WorkState.scheduled ||
        existing?.state == WorkState.running;

    // A completed unique WorkManager request is also the durable result of a
    // repeated schedule call. Reuse it only when the project has not changed
    // since that completion and every prerequisite checkpoint still matches.
    if (existing?.state == WorkState.succeeded &&
        onlyClipId == null &&
        await _canReuseCompletedPipeline(
          repository: repository,
          projectId: projectId,
          sourceSha256: sourceSha256,
          expectedEngineId: expectedEngineId,
          discoveryExecutionProfile: discoveryExecutionProfile,
        )) {
      final verified = await _verifyCompletedArtifacts(
        repository: repository,
        projectId: projectId,
        sourceSha256: sourceSha256,
      );
      // The exported MP4 and per-clip record remain immutable on an idempotent
      // replay, while the manifest's run counters describe this replay rather
      // than the original render attempt. Keep the durable summary consistent
      // with the result returned to the caller.
      final manifest = await repository.loadExportManifest(projectId);
      if (manifest == null) {
        throw StateError(
          'The completed pipeline is missing its export manifest during replay.',
        );
      }
      manifest['newlyRenderedCount'] = 0;
      manifest['reusedCount'] = verified.candidatesCount;
      await repository.saveExportManifest(projectId, manifest);
      onProgress?.call('complete', 1);
      return ProcessingPipelineResult(
        sourceSha256: sourceSha256,
        exportedCount: 0,
        skippedCount: verified.candidatesCount,
        candidatesCount: verified.candidatesCount,
      );
    }

    final replacingTerminalWork = !active &&
        (existing?.state == WorkState.succeeded ||
            existing?.state == WorkState.failed ||
            existing?.state == WorkState.cancelled);
    if (!active) {
      await repository.saveJobState(
        projectId,
        status: ProjectJobStatus.running,
        stage: 'pipeline_pre_render_queued',
        progress: 0.02,
        cancelRequested: false,
      );
    }

    await Workmanager().registerOneOffTask(
      workName,
      taskName,
      inputData: inputData,
      existingWorkPolicy:
          active ? ExistingWorkPolicy.keep : ExistingWorkPolicy.replace,
      tag: 'cutawan-pipeline-$projectId',
      constraints: expectedEngineId.startsWith('deepgram:')
          ? Constraints(networkType: NetworkType.connected)
          : null,
      foregroundServiceConfig: ForegroundServiceConfig(
        notificationTitle: 'CUTAWAN',
        notificationText: 'Preparing and exporting your video in the background',
        notificationChannelId: 'cutawan_pipeline',
        notificationChannelName: 'CUTAWAN project processing',
        notificationId: _foregroundNotificationId,
        foregroundServiceType: ForegroundServiceType.dataSync,
      ),
    );

    var missingStateReads = 0;
    var staleTerminalStateReads = 0;
    while (true) {
      final info = await Workmanager().getWorkInfo(workName);
      if (info == null) {
        missingStateReads++;
        if (missingStateReads > 30) {
          throw StateError(
            'Android WorkManager did not expose the project pipeline task.',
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
          if (current != null) {
            onProgress?.call(
              current.job.stage,
              current.job.progress.clamp(0.02, 0.99).toDouble(),
            );
          }
          await Future<void>.delayed(const Duration(milliseconds: 700));
          break;
        case WorkState.succeeded:
        case WorkState.failed:
        case WorkState.cancelled:
          final current = await repository.load(projectId);
          if (current?.job.status == ProjectJobStatus.completed &&
              current?.job.stage == 'complete' &&
              current?.job.progress == 1) {
            final result = await _verifyCompletedArtifacts(
              repository: repository,
              projectId: projectId,
              sourceSha256: sourceSha256,
            );
            onProgress?.call('complete', 1);
            return result;
          }

          // When replacing a prior terminal unique request, WorkManager can
          // briefly expose that old terminal WorkInfo before the replacement
          // reaches ENQUEUED/RUNNING. The project is set to the queued state
          // before registration; wait for that new attempt to advance rather
          // than validating the old success against the new running job.
          if (replacingTerminalWork &&
              (current?.job.status == ProjectJobStatus.running ||
                  current?.job.status == ProjectJobStatus.prepared)) {
            if (current?.job.stage == 'pipeline_pre_render_queued') {
              staleTerminalStateReads++;
              if (staleTerminalStateReads > 30) {
                throw StateError(
                  'WorkManager did not start the replacement pipeline attempt '
                  'after the previous terminal request.',
                );
              }
            } else {
              staleTerminalStateReads = 0;
            }
            onProgress?.call(
              current!.job.stage,
              current.job.progress.clamp(0.02, 0.99).toDouble(),
            );
            await Future<void>.delayed(const Duration(milliseconds: 700));
            break;
          }

          if (info.state == WorkState.failed) {
            throw StateError(
              'Background project pipeline failed '
              '(${current?.job.stage ?? 'unknown stage'}).',
            );
          }
          if (info.state == WorkState.cancelled) {
            throw const ProcessingCancelled();
          }
          throw StateError(
            'Background project pipeline reported success without a completed '
            'project state (${current?.job.status.name ?? 'missing'}/'
            '${current?.job.stage ?? 'unknown stage'}).',
          );
      }
    }
  }

  static Future<bool> _canReuseCompletedPipeline({
    required LocalProjectRepository repository,
    required String projectId,
    required String sourceSha256,
    required String expectedEngineId,
    required Map<String, Object?> discoveryExecutionProfile,
  }) async {
    final project = await repository.load(projectId);
    if (project == null ||
        project.job.status != ProjectJobStatus.completed ||
        project.job.stage != 'complete' ||
        project.job.progress < 1 ||
        project.job.cancelRequested ||
        project.updatedAtUtc.isAfter(project.job.updatedAtUtc)) {
      return false;
    }

    final transcript = await repository.loadTranscript(projectId);
    final candidates = await repository.loadCandidates(projectId);
    final reframe = await repository.loadReframePlan(projectId);
    final receipt = await repository.loadDiscoveryReceipt(projectId);
    if (transcript == null ||
        candidates == null ||
        reframe == null ||
        receipt == null) {
      return false;
    }

    transcript.validate();
    candidates.validate();
    reframe.validate();
    final profileJson = jsonEncode(discoveryExecutionProfile);
    if (!transcript.wordTimingReliable ||
        transcript.whisperModelId !=
            ProcessingTranscriptionStageService.transcriptModelIdForEngine(
              expectedEngineId,
            ) ||
        receipt['sourceSha256'] != sourceSha256 ||
        receipt['executionProfileJson'] != profileJson ||
        receipt['candidateCount'] != candidates.candidates.length) {
      return false;
    }

    final jobs = ProcessingJobService(repository: repository);
    final transcriptFingerprint = jobs.transcriptFingerprint(
      sourceSha256: sourceSha256,
      transcriptPayload: transcript.toJson(),
    );
    final checkpoints = <String, Object?>{
      'inspecting': 'android-media-metadata-v1',
      'transcribing': '${expectedEngineId.trim()}-word-timestamps-v1',
      'discovering': ProcessingDiscoveryStageService.stageConfiguration(
        project,
        discoveryExecutionProfile,
        transcriptFingerprint: transcriptFingerprint,
      ),
      'reframing': ProcessingStageWorkScheduler.reframeStageConfiguration(
        project,
      ),
    };
    for (final entry in checkpoints.entries) {
      final fingerprint = jobs.stageFingerprint(
        sourceSha256: sourceSha256,
        stage: entry.key,
        configuration: entry.value,
      );
      if (!await jobs.hasCheckpoint(
        projectId,
        stage: entry.key,
        fingerprint: fingerprint,
      )) {
        return false;
      }
    }
    return true;
  }

  static Future<ProcessingPipelineResult> _verifyCompletedArtifacts({
    required LocalProjectRepository repository,
    required String projectId,
    required String sourceSha256,
  }) async {
    final project = await repository.load(projectId);
    if (project == null ||
        project.job.status != ProjectJobStatus.completed ||
        project.job.stage != 'complete' ||
        project.job.progress < 1) {
      throw StateError(
        'The background pipeline worker finished without committing a completed export.',
      );
    }
    final candidates = await repository.loadCandidates(projectId);
    final manifest = await repository.loadExportManifest(projectId);
    final records = await repository.loadExportRecords(projectId);
    if (candidates == null || manifest == null) {
      throw StateError('The completed pipeline is missing its candidate or export manifest.');
    }
    candidates.validate();
    final manifestExports = manifest['exports'];
    if (manifest['sourceSha256'] != sourceSha256 ||
        manifest['candidateCount'] != candidates.candidates.length ||
        manifest['exportedCount'] != candidates.candidates.length ||
        manifestExports is! List ||
        manifestExports.length != candidates.candidates.length ||
        records.length != candidates.candidates.length) {
      throw StateError('The completed export manifest does not match the project.');
    }

    final recordsByClip = <String, Map<String, dynamic>>{};
    for (final record in records) {
      final clipId = record['clipId'];
      if (clipId is! String || recordsByClip.containsKey(clipId)) {
        throw StateError('The completed export records contain an invalid or duplicate clip ID.');
      }
      recordsByClip[clipId] = record;
    }

    final exporter = VideoExportService();
    for (final candidate in candidates.candidates) {
      final record = recordsByClip[candidate.id];
      if (record == null ||
          record['projectId'] != projectId ||
          record['validated'] != true ||
          record['fullyDecodeValidated'] != true ||
          record['outputUri'] is! String ||
          record['sha256'] is! String ||
          !ProcessingJobService.isSha256(record['sha256'] as String) ||
          record['sizeBytes'] is! num ||
          record['durationMs'] is! num ||
          record['width'] is! num ||
          record['height'] is! num ||
          (project.preferences.captionsEnabled &&
              (record['subtitleSrtPath'] is! String ||
                  record['subtitleAssPath'] is! String))) {
        throw StateError('Export validation is incomplete for candidate ${candidate.id}.');
      }
      if (!await exporter.verifyExport(
        outputUri: record['outputUri'] as String,
        sha256: record['sha256'] as String,
        sizeBytes: (record['sizeBytes'] as num).toInt(),
        durationMs: (record['durationMs'] as num).toInt(),
        width: (record['width'] as num).toInt(),
        height: (record['height'] as num).toInt(),
      )) {
        throw StateError('The exported MP4 for ${candidate.id} failed full-decode verification.');
      }
      if (project.preferences.captionsEnabled) {
        for (final entry in <String, String>{
          'SRT': record['subtitleSrtPath'] as String,
          'ASS': record['subtitleAssPath'] as String,
        }.entries) {
          final sidecar = File(entry.value);
          if (!await sidecar.exists() || await sidecar.length() == 0) {
            throw StateError('${entry.key} caption sidecar is missing for ${candidate.id}.');
          }
        }
      }
    }
    final exportedCount = (manifest['newlyRenderedCount'] as num?)?.toInt() ?? 0;
    final reusedCount = (manifest['reusedCount'] as num?)?.toInt() ??
        (records.length - exportedCount);
    if (exportedCount < 0 ||
        reusedCount < 0 ||
        exportedCount + reusedCount != records.length) {
      throw StateError('The export manifest contains inconsistent render counts.');
    }
    return ProcessingPipelineResult(
      sourceSha256: sourceSha256,
      exportedCount: exportedCount,
      skippedCount: reusedCount,
      candidatesCount: candidates.candidates.length,
    );
  }

  Future<ProcessingBackgroundWorkState?> stateForProject(
    String projectId,
  ) async {
    if (!Platform.isAndroid) return null;
    try {
      final info = await Workmanager().getWorkInfo(uniqueWorkName(projectId));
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
    final state = await stateForProject(projectId);
    if (state != ProcessingBackgroundWorkState.scheduled &&
        state != ProcessingBackgroundWorkState.running) {
      return false;
    }
    try {
      await Workmanager().cancelByUniqueName(uniqueWorkName(projectId));
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } on UnsupportedError {
      return false;
    }
  }

  static Future<void> executeTask(Map<String, dynamic>? inputData) async {
    final data = _validateInputData(inputData);
    final projectId = data['projectId'] as String;
    final sourceSha256 = data['sourceSha256'] as String;
    final expectedEngineId = data['expectedEngineId'] as String;
    final profileJson = data['discoveryExecutionProfileJson'] as String;
    final onlyClipId = data['onlyClipId'] as String?;
    final profile = Map<String, Object?>.from(
      jsonDecode(profileJson) as Map<String, dynamic>,
    );

    final repository = LocalProjectRepository();
    final jobs = ProcessingJobService(repository: repository);
    var currentStage = 'loading_project';
    var pendingProgressWrites = Future<void>.value();

    void persistProgress(String stage, double progress) {
      pendingProgressWrites = pendingProgressWrites.then((_) async {
        try {
          await repository.saveJobProgressIfRunning(
            projectId,
            stage: stage,
            progress: progress,
          );
        } catch (_) {
          // A progress write must not interrupt active transcription.
        }
      });
    }

    try {
      final loadedProject = await repository.load(projectId);
      if (loadedProject == null) {
        throw StateError('The project no longer exists.');
      }
      var project = loadedProject;
      if (await jobs.isCancellationRequested(projectId)) {
        throw const ProcessingCancelled();
      }
      final actualSourceSha = await jobs.fingerprintSource(project);
      if (actualSourceSha != sourceSha256) {
        throw StateError('The source changed after the project pipeline was queued.');
      }

      currentStage = 'inspecting';
      await _runCheckpointedStage(
        repository: repository,
        jobs: jobs,
        project: project,
        sourceSha256: sourceSha256,
        stage: 'inspecting',
        progress: 0.04,
        configuration: 'android-media-metadata-v1',
        artifactPaths: const <String>[],
        work: () async {
          final inspected = await AndroidVideoPicker.inspectVideo(project.source.uri);
          final source = project.source;
          final changed = source.sizeBytes != inspected.sizeBytes ||
              source.durationMs != inspected.durationMs ||
              source.width != inspected.width ||
              source.height != inspected.height ||
              source.rotationDegrees != inspected.rotationDegrees ||
              source.mimeType != inspected.mimeType;
          if (changed) {
            await repository.refreshSource(projectId, inspected);
            final refreshedProject = await repository.load(projectId);
            if (refreshedProject == null) {
              throw StateError('The project disappeared after source inspection.');
            }
            project = refreshedProject;
          }
        },
      );
      final inspectedProject = await repository.load(projectId);
      if (inspectedProject == null) {
        throw StateError('The project no longer exists after source inspection.');
      }
      project = inspectedProject;

      currentStage = 'transcribing';
      await _runCheckpointedStage(
        repository: repository,
        jobs: jobs,
        project: project,
        sourceSha256: sourceSha256,
        stage: 'transcribing',
        progress: 0.12,
        configuration: '${expectedEngineId.trim()}-word-timestamps-v1',
        artifactPaths: const <String>['transcript.json'],
        work: () async {
          final result = await ProcessingTranscriptionStageService(
            repository: repository,
            jobs: jobs,
          ).run(
            projectId: projectId,
            expectedEngineId: expectedEngineId,
            onProgress: (percent) {
              final normalized = (percent.clamp(0, 100) / 100);
              persistProgress(
                'transcribing_background_running',
                0.12 + 0.20 * normalized,
              );
            },
            onStage: (stage, percent) {
              final normalized = percent == null
                  ? 0.12
                  : 0.12 + 0.20 * (percent.clamp(0, 100) / 100);
              persistProgress(stage, normalized);
            },
          );
          await pendingProgressWrites;
          result.transcript.validate();
          if (!result.transcript.wordTimingReliable ||
              result.engineId != expectedEngineId) {
            throw StateError(
              'Background transcription did not produce reliable requested-engine output.',
            );
          }
        },
      );

      final transcriptForDiscovery = await repository.loadTranscript(projectId);
      if (transcriptForDiscovery == null) {
        throw StateError('Transcription completed without a persisted transcript.');
      }
      transcriptForDiscovery.validate();
      if (!transcriptForDiscovery.wordTimingReliable ||
          transcriptForDiscovery.whisperModelId !=
              ProcessingTranscriptionStageService.transcriptModelIdForEngine(
                expectedEngineId,
              )) {
        throw StateError(
          'The persisted transcript does not match the requested transcription engine.',
        );
      }
      final transcriptFingerprint = jobs.transcriptFingerprint(
        sourceSha256: sourceSha256,
        transcriptPayload: transcriptForDiscovery.toJson(),
      );

      currentStage = 'discovering';
      await _runCheckpointedStage(
        repository: repository,
        jobs: jobs,
        project: project,
        sourceSha256: sourceSha256,
        stage: 'discovering',
        progress: 0.42,
        configuration: ProcessingDiscoveryStageService.stageConfiguration(
          project,
          profile,
          transcriptFingerprint: transcriptFingerprint,
        ),
        artifactPaths: const <String>['candidates.json'],
        work: () async {
          final receipt = await ProcessingDiscoveryStageService(
            repository: repository,
            jobs: jobs,
          ).run(
            projectId: projectId,
            sourceSha256: sourceSha256,
            expectedExecutionProfileJson: profileJson,
          );
          final candidates = await repository.loadCandidates(projectId);
          if (candidates == null) {
            throw StateError('Discovery did not persist its candidate artifact.');
          }
          candidates.validate();
          if (receipt.sourceSha256 != sourceSha256 ||
              receipt.executionProfileJson != profileJson ||
              receipt.candidateCount != candidates.candidates.length) {
            throw StateError('Discovery returned a mismatched durable receipt.');
          }
        },
      );

      currentStage = 'reframing';
      await _runCheckpointedStage(
        repository: repository,
        jobs: jobs,
        project: project,
        sourceSha256: sourceSha256,
        stage: 'reframing',
        progress: 0.53,
        configuration:
            ProcessingStageWorkScheduler.reframeStageConfiguration(project),
        artifactPaths: const <String>['reframe.json'],
        work: () async {
          final plan = await ProcessingReframeStageService(
            repository: repository,
            jobs: jobs,
          ).run(projectId: projectId);
          plan.validate();
        },
      );

      await pendingProgressWrites;
      if (await jobs.isCancellationRequested(projectId)) {
        throw const ProcessingCancelled();
      }
      await _verifyPreparedArtifacts(
        repository: repository,
        projectId: projectId,
        sourceSha256: sourceSha256,
        expectedEngineId: expectedEngineId,
        discoveryExecutionProfile: profile,
      );
      await repository.saveJobState(
        projectId,
        status: ProjectJobStatus.prepared,
        stage: 'pipeline_analysis_ready_for_resume',
        progress: 0.58,
        cancelRequested: false,
      );
      if (await jobs.isCancellationRequested(projectId)) {
        throw const ProcessingCancelled();
      }

      currentStage = 'captioning';
      await ProcessingPipelineService(
        repository: repository,
        jobs: jobs,
      ).run(
        projectId: projectId,
        transcribe: (currentProject, _) async {
          await ProcessingTranscriptionStageService(
            repository: repository,
            jobs: jobs,
          ).run(
            projectId: currentProject.id,
            expectedEngineId: expectedEngineId,
          );
        },
        discover: (currentProject, fingerprint, _) async {
          await ProcessingDiscoveryStageService(
            repository: repository,
            jobs: jobs,
          ).run(
            projectId: currentProject.id,
            sourceSha256: fingerprint,
            expectedExecutionProfileJson: profileJson,
          );
        },
        analyzeFraming: (currentProject, _) async {
          await ProcessingReframeStageService(
            repository: repository,
            jobs: jobs,
          ).run(projectId: currentProject.id);
        },
        onlyClipId: onlyClipId,
        transcriptionEngine: expectedEngineId,
        discoveryExecutionFingerprint: profile,
        onProgress: (stage, progress) {
          currentStage = stage;
          persistProgress(stage, progress);
        },
      );
      await pendingProgressWrites;
    } on ProcessingCancelled {
      await jobs.cancel(projectId);
      rethrow;
    } catch (error) {
      try {
        final current = await repository.load(projectId);
        if (current != null &&
            current.job.status != ProjectJobStatus.failed &&
            current.job.status != ProjectJobStatus.cancelled &&
            current.job.status != ProjectJobStatus.completed) {
          final prefix = currentStage == 'captioning' ||
                  currentStage.startsWith('rendering') ||
                  currentStage == 'validating'
              ? 'pipeline'
              : 'pipeline_pre_render';
          await jobs.fail(
            projectId,
            stage: '${prefix}_${currentStage}_${error.runtimeType}',
          );
        }
      } catch (_) {
        // Preserve the original worker failure and its last durable stage.
      }
      rethrow;
    }
  }

  static Future<void> _runCheckpointedStage({
    required LocalProjectRepository repository,
    required ProcessingJobService jobs,
    required CutawanProject project,
    required String sourceSha256,
    required String stage,
    required double progress,
    required Object configuration,
    required List<String> artifactPaths,
    required Future<void> Function() work,
  }) async {
    final fingerprint = jobs.stageFingerprint(
      sourceSha256: sourceSha256,
      stage: stage,
      configuration: configuration,
    );
    if (await jobs.hasCheckpoint(
      project.id,
      stage: stage,
      fingerprint: fingerprint,
    )) {
      return;
    }
    await jobs.setStage(
      project.id,
      stage: stage,
      progress: progress,
    );
    await work();
    if (await jobs.isCancellationRequested(project.id)) {
      throw const ProcessingCancelled();
    }
    await jobs.saveCheckpoint(
      project.id,
      stage: stage,
      fingerprint: fingerprint,
      artifactPaths: artifactPaths,
    );
  }

  static Map<String, dynamic> _validateInputData(
    Map<String, dynamic>? inputData,
  ) {
    final projectId = inputData?['projectId'];
    final sourceSha256 = inputData?['sourceSha256'];
    final engineId = inputData?['expectedEngineId'];
    final profileJson = inputData?['discoveryExecutionProfileJson'];
    if (projectId is! String ||
        !RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(projectId) ||
        sourceSha256 is! String ||
        !ProcessingJobService.isSha256(sourceSha256) ||
        engineId is! String ||
        engineId.isEmpty ||
        engineId.length > 256 ||
        !RegExp(r'^[A-Za-z0-9_.:-]+$').hasMatch(engineId) ||
        (inputData?['onlyClipId'] != null &&
            (inputData?['onlyClipId'] is! String ||
                !RegExp(r'^[A-Za-z0-9_-]{1,160}$')
                    .hasMatch(inputData!['onlyClipId'] as String))) ||
        profileJson is! String ||
        utf8.encode(profileJson).length > _maximumExecutionProfileBytes) {
      throw const FormatException('Background project pipeline input is malformed.');
    }
    final decoded = jsonDecode(profileJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Background project pipeline profile is malformed.');
    }
    return Map<String, dynamic>.from(inputData!);
  }

  static Future<void> _verifyPreparedArtifacts({
    required LocalProjectRepository repository,
    required String projectId,
    required String sourceSha256,
    required String expectedEngineId,
    required Map<String, Object?> discoveryExecutionProfile,
  }) async {
    final project = await repository.load(projectId);
    if (project == null) {
      throw StateError('The project is missing at the analysis handoff.');
    }
    final jobs = ProcessingJobService(repository: repository);
    final transcript = await repository.loadTranscript(projectId);
    final candidates = await repository.loadCandidates(projectId);
    final reframe = await repository.loadReframePlan(projectId);
    final receipt = await repository.loadDiscoveryReceipt(projectId);
    if (transcript == null || candidates == null || reframe == null || receipt == null) {
      throw StateError('A required pre-render artifact is missing.');
    }
    transcript.validate();
    candidates.validate();
    reframe.validate();
    if (!transcript.wordTimingReliable ||
        transcript.whisperModelId !=
            ProcessingTranscriptionStageService.transcriptModelIdForEngine(
              expectedEngineId,
            ) ||
        receipt['sourceSha256'] != sourceSha256 ||
        receipt['executionProfileJson'] != jsonEncode(discoveryExecutionProfile) ||
        receipt['candidateCount'] != candidates.candidates.length) {
      throw StateError('A pre-render artifact or discovery receipt does not match this request.');
    }

    final checkpoints = <String, Object?>{
      'inspecting': 'android-media-metadata-v1',
      'transcribing': '${expectedEngineId.trim()}-word-timestamps-v1',
      'discovering': ProcessingDiscoveryStageService.stageConfiguration(
        project,
        discoveryExecutionProfile,
        transcriptFingerprint: jobs.transcriptFingerprint(
          sourceSha256: sourceSha256,
          transcriptPayload: transcript.toJson(),
        ),
      ),
      'reframing': ProcessingStageWorkScheduler.reframeStageConfiguration(project),
    };
    for (final entry in checkpoints.entries) {
      final fingerprint = jobs.stageFingerprint(
        sourceSha256: sourceSha256,
        stage: entry.key,
        configuration: entry.value,
      );
      if (!await jobs.hasCheckpoint(
        projectId,
        stage: entry.key,
        fingerprint: fingerprint,
      )) {
        throw StateError('The ${entry.key} checkpoint is missing or stale.');
      }
    }
  }
}
