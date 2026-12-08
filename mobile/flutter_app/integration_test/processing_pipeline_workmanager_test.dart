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
import 'package:cutawan_mobile/services/processing_job_service.dart';
import 'package:cutawan_mobile/services/processing_pipeline_work_scheduler.dart';
import 'package:cutawan_mobile/services/processing_workmanager_dispatcher.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'WorkManager coordinates pre-render stages headlessly and persists verified handoff',
    (tester) async {
      final completed = await tester.runAsync(() async {
        await Workmanager().initialize(cutawanWorkmanagerDispatcher);

        final asset = await rootBundle.load(
          'assets/testdata/pipeline-coordinator-workmanager.mp4',
        );
        final temporaryDirectory = await getTemporaryDirectory();
        final fixture = File(
          temporaryDirectory.path +
              Platform.pathSeparator +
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
            captionsEnabled: false,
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

          await const ProcessingPipelineWorkScheduler().scheduleAndWait(
            repository: repository,
            projectId: project.id,
            sourceSha256: sourceSha256,
            expectedEngineId: engineId,
            discoveryExecutionProfile: profile,
            onProgress: (stage, progress) {
              progressEvents.add(stage + ':' + progress.toStringAsFixed(2));
            },
          );

          final workInfo = await Workmanager().getWorkInfo(workName);
          final savedProject = await repository.load(project.id);
          final savedTranscript = await repository.loadTranscript(project.id);
          final candidates = await repository.loadCandidates(project.id);
          final receipt = await repository.loadDiscoveryReceipt(project.id);
          final reframe = await repository.loadReframePlan(project.id);

          if (workInfo?.state != WorkState.succeeded) {
            throw StateError(
              'Pipeline coordinator WorkManager state is ' +
                  (workInfo?.state.toString() ?? 'missing') +
                  '.',
            );
          }
          if (savedProject?.job.status != ProjectJobStatus.prepared ||
              savedProject?.job.stage != 'pipeline_analysis_ready_for_resume' ||
              savedProject?.job.progress != 0.58) {
            throw StateError(
              'Pipeline coordinator did not persist its prepared handoff state: ' +
                  (savedProject?.job.status.toString() ?? 'missing') +
                  '/' +
                  (savedProject?.job.stage ?? 'missing') +
                  '/' +
                  (savedProject?.job.progress?.toString() ?? 'missing') +
                  '.',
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
              reframe == null) {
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
            configuration: <String, Object?>{
              'requestedClipCount': project.preferences.requestedClipCount,
              'durationMode': project.preferences.durationMode.name,
              'customMinimumSeconds':
                  project.preferences.customMinimumSeconds,
              'customMaximumSeconds':
                  project.preferences.customMaximumSeconds,
              'engine': 'evidence-ranking-qwen-optional-v3-workmanager',
              'executionFingerprint': profile,
            },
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
              !progressEvents.last.startsWith(
                'pipeline_analysis_ready_for_resume:',
              )) {
            throw StateError(
              'Pipeline coordinator did not publish its verified handoff progress.',
            );
          }

          return <String, Object?>{
            'workState': workInfo?.state.name,
            'finalStage': savedProject!.job.stage,
            'candidateCount': candidates.candidates.length,
            'reframeSegments': reframe.shots.length,
            'checkpoints': checkpoints,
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
      expect(completed['finalStage'], 'pipeline_analysis_ready_for_resume');
      expect(completed['candidateCount'], 1);
      expect(
        (completed['checkpoints'] as Map<String, bool>).values,
        everyElement(isTrue),
      );
    },
    timeout: const Timeout(Duration(minutes: 9)),
  );
}
