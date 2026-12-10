import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import 'package:cutawan_mobile/domain/clip_preferences.dart';
import 'package:cutawan_mobile/domain/project_contract.dart';
import 'package:cutawan_mobile/domain/transcript_contract.dart';
import 'package:cutawan_mobile/services/android_video_picker.dart';
import 'package:cutawan_mobile/services/local_project_repository.dart';
import 'package:cutawan_mobile/services/processing_discovery_execution_profile.dart';
import 'package:cutawan_mobile/services/processing_discovery_stage_service.dart';
import 'package:cutawan_mobile/services/processing_job_service.dart';
import 'package:cutawan_mobile/services/processing_pipeline_work_scheduler.dart';
import 'package:cutawan_mobile/services/processing_workmanager_dispatcher.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'WorkManager runs captioned exports headlessly and resumes idempotently',
    (tester) async {
      final completed = await tester.runAsync(() async {
        await Workmanager().initialize(cutawanWorkmanagerDispatcher);

        final asset = await rootBundle.load(
          'assets/testdata/pipeline-coordinator-workmanager.mp4',
        );
        final temporaryDirectory = await getTemporaryDirectory();
        final fixture = File(
          '${temporaryDirectory.path}${Platform.pathSeparator}'
          'cutawan-pipeline-coordinator-fixture.mp4',
        );
        await fixture.writeAsBytes(
          asset.buffer.asUint8List(),
          flush: true,
        );

        final sourceUri = Uri.file(fixture.path).toString();
        final source = await AndroidVideoPicker.inspectVideo(sourceUri);
        if (source.durationMs < 7900 ||
            source.durationMs > 8100 ||
            source.width != 160 ||
            source.height != 120) {
          throw StateError(
            'Pipeline coordinator fixture metadata is unexpected.',
          );
        }

        final repository = LocalProjectRepository();
        final project = CutawanProject.create(
          source: source,
          preferences: const ClipPreferences(
            requestedClipCount: 1,
            durationMode: ClipDurationMode.custom,
            customMinimumSeconds: 5,
            customMaximumSeconds: 6,
            captionsEnabled: true,
             captionAnimationId: 'karaoke_fill',
          ),
          now: DateTime.now().toUtc(),
        );
        final jobs = ProcessingJobService(repository: repository);
        const engineId = 'test-seeded-transcript-v1';
        var workName = '';

        try {
          await repository.save(project);
          final sourceSha256 = await jobs.fingerprintSource(project);
          final now = DateTime.now().toUtc();
          const words = <TranscriptWord>[
            TranscriptWord(
              text: 'The',
              startMs: 400,
              endMs: 850,
              probability: 1,
            ),
            TranscriptWord(
              text: 'background',
              startMs: 1000,
              endMs: 1900,
              probability: 1,
            ),
            TranscriptWord(
              text: 'pipeline',
              startMs: 2000,
              endMs: 2900,
              probability: 1,
            ),
            TranscriptWord(
              text: 'worker',
              startMs: 3000,
              endMs: 3800,
              probability: 1,
            ),
            TranscriptWord(
              text: 'completed',
              startMs: 3900,
              endMs: 4900,
              probability: 1,
            ),
            TranscriptWord(
              text: 'the',
              startMs: 5000,
              endMs: 5200,
              probability: 1,
            ),
            TranscriptWord(
              text: 'test.',
              startMs: 5300,
              endMs: 6100,
              probability: 1,
            ),
          ];
          final transcriptText = words.map((word) => word.text).join(' ');
          final transcript = CutawanTranscript(
            schemaVersion: CutawanTranscript.currentSchemaVersion,
            language: 'en',
            text: transcriptText,
            sourceDurationMs: source.durationMs,
            createdAtUtc: now,
            segments: <TranscriptSegment>[
              TranscriptSegment(
                text: transcriptText,
                startMs: words.first.startMs,
                endMs: words.last.endMs,
                words: words,
              ),
            ],
            audioEnergy: const <AudioEnergyWindow>[],
            visualSamples: const <VisualSceneSample>[],
            wordTimingReliable: true,
            whisperModelId: engineId,
          );
          await repository.saveTranscript(project.id, transcript);

          // This deterministic fixture checkpoint models a valid transcript
          // produced by an earlier run. It lets the WorkManager integration
          // exercise real inspection, discovery and reframe workers without
          // downloading Whisper weights or requiring a paid cloud account.
          final transcriptionFingerprint = jobs.stageFingerprint(
            sourceSha256: sourceSha256,
            stage: 'transcribing',
            configuration: '$engineId-word-timestamps-v1',
          );
          await jobs.saveCheckpoint(
            project.id,
            stage: 'transcribing',
            fingerprint: transcriptionFingerprint,
            artifactPaths: const <String>['transcript.json'],
          );

          final profile = await ProcessingDiscoveryExecutionProfile.load();
          workName = ProcessingPipelineWorkScheduler.uniqueWorkName(project.id);
          final progressEvents = <String>[];

          final firstResult =
              await const ProcessingPipelineWorkScheduler().scheduleAndWait(
            repository: repository,
            projectId: project.id,
            sourceSha256: sourceSha256,
            expectedEngineId: engineId,
            discoveryExecutionProfile: profile,
            onProgress: (stage, progress) {
              progressEvents.add('$stage:${progress.toStringAsFixed(2)}');
            },
          );

          final workInfo = await Workmanager().getWorkInfo(workName);
          final savedProject = await repository.load(project.id);
          final savedTranscript = await repository.loadTranscript(project.id);
          final candidates = await repository.loadCandidates(project.id);
          final receipt = await repository.loadDiscoveryReceipt(project.id);
          final reframe = await repository.loadReframePlan(project.id);
          final firstExportRecords = await repository.loadExportRecords(project.id);
          final firstManifest = await repository.loadExportManifest(project.id);

          if (workInfo?.state != WorkState.succeeded) {
            throw StateError(
              'Pipeline coordinator WorkManager state is ${workInfo?.state ?? 'missing'}.',
            );
          }
          if (savedProject == null) {
            throw StateError('Pipeline coordinator did not persist the project.');
          }
          final savedJob = savedProject.job;
          if (savedJob.status != ProjectJobStatus.completed ||
              savedJob.stage != 'complete' ||
              savedJob.progress != 1 ||
              firstResult.exportedCount != 1 ||
              firstResult.skippedCount != 0 ||
              firstResult.candidatesCount != 1) {
            throw StateError(
              'The background pipeline did not finish captioning and export: '
              '${savedJob.status}/${savedJob.stage}/${savedJob.progress}.',
            );
          }
          if (savedTranscript == null ||
              savedTranscript.words.length != words.length ||
              candidates == null ||
              candidates.candidates.length != 1 ||
              receipt == null ||
              receipt['sourceSha256'] != sourceSha256 ||
              receipt['candidateCount'] != candidates.candidates.length ||
              receipt['executionProfileJson'] !=
                  ProcessingDiscoveryExecutionProfile.encode(profile) ||
              reframe == null ||
              firstExportRecords.length != 1 ||
              firstManifest == null ||
              firstManifest['exportedCount'] != 1 ||
              firstManifest['newlyRenderedCount'] != 1 ||
              firstManifest['reusedCount'] != 0) {
            throw StateError(
              'Pipeline coordinator did not persist all expected analysis artifacts.',
            );
          }

          candidates.validate();
          reframe.validate();
          final inspectionFingerprint = jobs.stageFingerprint(
            sourceSha256: sourceSha256,
            stage: 'inspecting',
            configuration: 'android-media-metadata-v1',
          );
          final discoveryFingerprint = jobs.stageFingerprint(
            sourceSha256: sourceSha256,
            stage: 'discovering',
            configuration: ProcessingDiscoveryStageService.stageConfiguration(
              project,
              profile,
              transcriptFingerprint: jobs.transcriptFingerprint(
                sourceSha256: sourceSha256,
                transcriptPayload: savedTranscript.toJson(),
              ),
            ),
          );
          final reframeFingerprint = jobs.stageFingerprint(
            sourceSha256: sourceSha256,
            stage: 'reframing',
            configuration: <String, Object?>{
              'aspectRatio': project.preferences.aspectRatio.name,
              'speakerTrackingEnabled':
                  project.preferences.speakerTrackingEnabled,
              'engine': 'conservative-frame-reframe-v1',
            },
          );
          final checkpoints = <String, bool>{
            'inspecting': await jobs.hasCheckpoint(
              project.id,
              stage: 'inspecting',
              fingerprint: inspectionFingerprint,
            ),
            'transcribing': await jobs.hasCheckpoint(
              project.id,
              stage: 'transcribing',
              fingerprint: transcriptionFingerprint,
            ),
            'discovering': await jobs.hasCheckpoint(
              project.id,
              stage: 'discovering',
              fingerprint: discoveryFingerprint,
            ),
            'reframing': await jobs.hasCheckpoint(
              project.id,
              stage: 'reframing',
              fingerprint: reframeFingerprint,
            ),
          };
          if (checkpoints.values.any((value) => !value)) {
            throw StateError(
              'Pipeline coordinator checkpoints are incomplete: $checkpoints',
            );
          }
          if (progressEvents.isEmpty ||
              !progressEvents.last.startsWith('complete:')) {
            throw StateError(
              'The durable pipeline did not publish terminal completion progress.',
            );
          }
          final firstExport = firstExportRecords.single;
          if (firstExport['validated'] != true ||
              firstExport['fullyDecodeValidated'] != true ||
              firstExport['subtitleSrtPath'] is! String ||
              firstExport['subtitleAssPath'] is! String ||
              !await File(firstExport['subtitleSrtPath'] as String).exists() ||
              !await File(firstExport['subtitleAssPath'] as String).exists()) {
            throw StateError(
              'The headless worker did not persist a decoded MP4 and both caption sidecars.',
            );
          }

          // Snapshot every durable pre-render artifact before scheduling the
          // same project again. The second invocation must reuse the four
          // matching checkpoints instead of rewriting stage outputs.
          final transcriptSnapshot = jsonEncode(savedTranscript.toJson());
          final candidatesSnapshot = jsonEncode(candidates.toJson());
          final discoveryReceiptSnapshot = jsonEncode(receipt);
          final reframeSnapshot = jsonEncode(reframe.toJson());
          final originalCandidateIds = candidates.candidates
              .map((candidate) => candidate.id)
              .toList(growable: false);
          final replayProgressEvents = <String>[];

          final replayResult =
              await const ProcessingPipelineWorkScheduler().scheduleAndWait(
            repository: repository,
            projectId: project.id,
            sourceSha256: sourceSha256,
            expectedEngineId: engineId,
            discoveryExecutionProfile: profile,
            onProgress: (stage, progress) {
              replayProgressEvents.add('$stage:${progress.toStringAsFixed(2)}');
            },
          );

          final replayWorkInfo = await Workmanager().getWorkInfo(workName);
          final replayProject = await repository.load(project.id);
          final replayTranscript = await repository.loadTranscript(project.id);
          final replayCandidates = await repository.loadCandidates(project.id);
          final replayReceipt = await repository.loadDiscoveryReceipt(project.id);
          final replayReframe = await repository.loadReframePlan(project.id);
          final replayExportRecords = await repository.loadExportRecords(project.id);
          final replayManifest = await repository.loadExportManifest(project.id);

          if (replayWorkInfo?.state != WorkState.succeeded ||
              replayProject == null ||
              replayProject.job.status != ProjectJobStatus.completed ||
              replayProject.job.stage != 'complete' ||
              replayProject.job.progress != 1 ||
              replayResult.exportedCount != 0 ||
              replayResult.skippedCount != 1) {
            throw StateError(
              'Idempotent replay did not reuse the completed MP4 export.',
            );
          }
          if (replayTranscript == null ||
              replayCandidates == null ||
              replayReceipt == null ||
              replayReframe == null) {
            throw StateError(
              'Idempotent pipeline replay lost a durable analysis artifact.',
            );
          }

          replayCandidates.validate();
          replayReframe.validate();
          final replayCandidateIds = replayCandidates.candidates
              .map((candidate) => candidate.id)
              .toList(growable: false);
          final replayDifferences = <String>[];
          if (jsonEncode(replayTranscript.toJson()) != transcriptSnapshot) {
            replayDifferences.add('transcript_changed');
          }
          if (jsonEncode(replayCandidates.toJson()) != candidatesSnapshot) {
            replayDifferences.add('candidates_changed');
          }
          if (jsonEncode(replayReceipt) != discoveryReceiptSnapshot) {
            replayDifferences.add('discovery_receipt_changed');
          }
          if (jsonEncode(replayReframe.toJson()) != reframeSnapshot) {
            replayDifferences.add('reframe_plan_changed');
          }
          if (replayExportRecords.length != 1) {
            replayDifferences.add('export_record_count=${replayExportRecords.length}');
          } else if (jsonEncode(replayExportRecords.single) !=
              jsonEncode(firstExport)) {
            replayDifferences.add('export_record_changed');
          }
          if (replayManifest?['newlyRenderedCount'] != 0) {
            replayDifferences.add(
              'manifest_newlyRenderedCount=${replayManifest?['newlyRenderedCount']}',
            );
          }
          if (replayManifest?['reusedCount'] != 1) {
            replayDifferences.add(
              'manifest_reusedCount=${replayManifest?['reusedCount']}',
            );
          }
          if (replayCandidateIds.length != originalCandidateIds.length) {
            replayDifferences.add('candidate_id_count_changed');
          } else if (replayCandidateIds.join('|') !=
              originalCandidateIds.join('|')) {
            replayDifferences.add('candidate_ids_changed');
          }
          if (replayDifferences.isNotEmpty) {
            throw StateError(
              'Idempotent pipeline replay failed: ${replayDifferences.join(', ')}.',
            );
          }

          final replayCheckpoints = <String, bool>{
            'inspecting': await jobs.hasCheckpoint(
              project.id,
              stage: 'inspecting',
              fingerprint: inspectionFingerprint,
            ),
            'transcribing': await jobs.hasCheckpoint(
              project.id,
              stage: 'transcribing',
              fingerprint: transcriptionFingerprint,
            ),
            'discovering': await jobs.hasCheckpoint(
              project.id,
              stage: 'discovering',
              fingerprint: discoveryFingerprint,
            ),
            'reframing': await jobs.hasCheckpoint(
              project.id,
              stage: 'reframing',
              fingerprint: reframeFingerprint,
            ),
          };
          if (replayCheckpoints.values.any((value) => !value) ||
              replayProgressEvents.isEmpty ||
              !replayProgressEvents.last.startsWith('complete:')) {
            throw StateError(
              'Idempotent pipeline replay lost a checkpoint or terminal completion.',
            );
          }

          final reprocessedEngineId = 'test-seeded-transcript-v2';
          final originalSegment = replayTranscript.segments.single;
          final reprocessedWords = originalSegment.words
              .asMap()
              .entries
              .map((entry) => TranscriptWord(
                    text: entry.key == 1 ? 'reprocessed' : entry.value.text,
                    startMs: entry.value.startMs,
                    endMs: entry.value.endMs,
                    probability: entry.value.probability,
                  ))
              .toList(growable: false);
          final reprocessedTranscript = CutawanTranscript(
            schemaVersion: replayTranscript.schemaVersion,
            language: replayTranscript.language,
            text: replayTranscript.text.replaceFirst('background', 'reprocessed'),
            sourceDurationMs: replayTranscript.sourceDurationMs,
            createdAtUtc: DateTime.now().toUtc(),
            segments: <TranscriptSegment>[
              TranscriptSegment(
                text: originalSegment.text.replaceFirst('background', 'reprocessed'),
                startMs: originalSegment.startMs,
                endMs: originalSegment.endMs,
                words: reprocessedWords,
              ),
            ],
            audioEnergy: replayTranscript.audioEnergy,
            visualSamples: replayTranscript.visualSamples,
            wordTimingReliable: replayTranscript.wordTimingReliable,
            whisperModelId: reprocessedEngineId,
          );
          await repository.saveTranscript(project.id, reprocessedTranscript);
          final reprocessedTranscriptionFingerprint = jobs.stageFingerprint(
            sourceSha256: sourceSha256,
            stage: 'transcribing',
            configuration: '$reprocessedEngineId-word-timestamps-v1',
          );
          await jobs.saveCheckpoint(
            project.id,
            stage: 'transcribing',
            fingerprint: reprocessedTranscriptionFingerprint,
            artifactPaths: const <String>['transcript.json'],
          );
          final reprocessedResult =
              await const ProcessingPipelineWorkScheduler().scheduleAndWait(
            repository: repository,
            projectId: project.id,
            sourceSha256: sourceSha256,
            expectedEngineId: reprocessedEngineId,
            discoveryExecutionProfile: profile,
          );

          final reprocessedProject = await repository.load(project.id);
          final reprocessedSavedTranscript =
              await repository.loadTranscript(project.id);
          final reprocessedCandidates =
              await repository.loadCandidates(project.id);
          final reprocessedReceipt =
              await repository.loadDiscoveryReceipt(project.id);
          final reprocessedPlan = await repository.loadReframePlan(project.id);
          final reprocessedExports = await repository.loadExportRecords(project.id);
          final reprocessedManifest = await repository.loadExportManifest(project.id);
          final reprocessedDiscoveryFingerprint = jobs.stageFingerprint(
            sourceSha256: sourceSha256,
            stage: 'discovering',
            configuration: ProcessingDiscoveryStageService.stageConfiguration(
              project,
              profile,
              transcriptFingerprint: jobs.transcriptFingerprint(
                sourceSha256: sourceSha256,
                transcriptPayload: reprocessedTranscript.toJson(),
              ),
            ),
          );
          if (reprocessedProject == null ||
              reprocessedProject.job.status != ProjectJobStatus.completed ||
              reprocessedProject.job.stage != 'complete' ||
              reprocessedProject.job.progress != 1 ||
              reprocessedResult.exportedCount != 1 ||
              reprocessedResult.skippedCount != 0 ||
              reprocessedExports.length != 1 ||
              reprocessedManifest?['newlyRenderedCount'] != 1 ||
              reprocessedManifest?['reusedCount'] != 0 ||
              reprocessedExports.single['sha256'] == firstExport['sha256'] ||
              reprocessedSavedTranscript == null ||
              reprocessedCandidates == null ||
              reprocessedReceipt == null ||
              reprocessedPlan == null ||
              reprocessedSavedTranscript.whisperModelId != reprocessedEngineId ||
              reprocessedReceipt['fingerprint'] == discoveryFingerprint ||
              !await jobs.hasCheckpoint(
                project.id,
                stage: 'discovering',
                fingerprint: reprocessedDiscoveryFingerprint,
              ) ||
              await jobs.hasCheckpoint(
                project.id,
                stage: 'discovering',
                fingerprint: discoveryFingerprint,
              ) ||
              !await jobs.hasCheckpoint(
                project.id,
                stage: 'transcribing',
                fingerprint: reprocessedTranscriptionFingerprint,
              ) ||
              !await jobs.hasCheckpoint(
                project.id,
                stage: 'reframing',
                fingerprint: reframeFingerprint,
              ) ||
              jsonEncode(reprocessedPlan.toJson()) != reframeSnapshot) {
            throw StateError(
              'A changed transcript did not invalidate only its dependent stages.',
            );
          }

          return <String, Object?>{
            'workState': workInfo?.state.name,
            'finalStage': reprocessedProject.job.stage,
            'candidateCount': candidates.candidates.length,
            'firstExportCount': firstResult.exportedCount,
            'replayExportCount': replayResult.exportedCount,
            'reprocessedExportCount': reprocessedResult.exportedCount,
            'captionSidecars': true,
            'reframeSegments': reframe.shots.length,
            'checkpoints': checkpoints,
            'replayWorkState': replayWorkInfo?.state.name,
            'replayVerified': true,
            'replayCheckpoints': replayCheckpoints,
            'replayCandidateCount': replayCandidates.candidates.length,
          };
        } finally {
          if (workName.isNotEmpty) {
            try {
              await Workmanager().cancelByUniqueName(workName);
            } catch (_) {
              // A completed task needs no further cleanup.
            }
          }
          await repository.delete(project.id);
          if (await fixture.exists()) {
            await fixture.delete();
          }
        }
      });

      expect(completed, isNotNull);
      expect(completed!['workState'], WorkState.succeeded.name);
      expect(completed['finalStage'], 'complete');
      expect(completed['candidateCount'], 1);
      expect(
        (completed['checkpoints'] as Map<String, bool>).values,
        everyElement(isTrue),
      );
      expect(completed['replayWorkState'], WorkState.succeeded.name);
      expect(completed['replayVerified'], isTrue);
      expect(completed['replayCandidateCount'], 1);
      expect(
        (completed['replayCheckpoints'] as Map<String, bool>).values,
        everyElement(isTrue),
      );
    },
    timeout: const Timeout(Duration(minutes: 9)),
  );
}
