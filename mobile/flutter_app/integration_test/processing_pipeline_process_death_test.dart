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
import 'package:cutawan_mobile/services/processing_stage_work_scheduler.dart';
import 'package:cutawan_mobile/services/processing_pipeline_work_scheduler.dart';
import 'package:cutawan_mobile/services/processing_workmanager_dispatcher.dart';

const _processDeathTestEnabled = bool.fromEnvironment(
  'CUTAWAN_PROCESS_DEATH_TEST',
);
const _forceStopTestEnabled = bool.fromEnvironment(
  'CUTAWAN_FORCE_STOP_TEST',
);
const _lifecycleTestEnabled =
    _processDeathTestEnabled || _forceStopTestEnabled;
const _lifecycleMode = _forceStopTestEnabled ? 'force_stop' : 'process_death';
const _engineId = _forceStopTestEnabled
    ? 'test-seeded-transcript-force-stop-v1'
    : 'test-seeded-transcript-process-death-v1';
const _markerFileName = 'cutawan-native-lifecycle-test.json';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    _forceStopTestEnabled
        ? 'WorkManager and Media3 resume one export after explicit Android Force Stop'
        : 'WorkManager and Media3 resume one export after abrupt app process death',
    (tester) async {
      final result = await tester.runAsync(() async {
        if (!_lifecycleTestEnabled ||
            _processDeathTestEnabled == _forceStopTestEnabled) {
          throw StateError(
            'Run exactly one lifecycle mode: CUTAWAN_PROCESS_DEATH_TEST or CUTAWAN_FORCE_STOP_TEST.',
          );
        }
        await Workmanager().initialize(cutawanWorkmanagerDispatcher);

        final supportDirectory = await getApplicationSupportDirectory();
        final marker = File(
          '${supportDirectory.path}${Platform.pathSeparator}$_markerFileName',
        );
        final repository = LocalProjectRepository();
        final jobs = ProcessingJobService(repository: repository);

        // First invocation creates and queues the deterministic project. The
        // native WorkManager worker pauses only after Media3 has begun rendering.
        // The host script then performs exactly one selected lifecycle action
        // (ordinary crash OR explicit Force Stop), relaunches, and runs this test again.
        if (!await marker.exists()) {
          final asset = await rootBundle.load(
            'assets/testdata/pipeline-coordinator-workmanager.mp4',
          );
          final fixture = File(
            '${supportDirectory.path}${Platform.pathSeparator}'
            'cutawan-native-lifecycle-fixture.mp4',
          );
          await fixture.writeAsBytes(asset.buffer.asUint8List(), flush: true);

          final sourceUri = Uri.file(fixture.path).toString();
          final source = await AndroidVideoPicker.inspectVideo(sourceUri);
          if (source.durationMs < 7900 ||
              source.durationMs > 8100 ||
              source.width != 160 ||
              source.height != 120) {
            throw StateError('Process-death fixture metadata is unexpected.');
          }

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
          await repository.save(project);
          final sourceSha256 = await jobs.fingerprintSource(project);
          const words = <TranscriptWord>[
            TranscriptWord(text: 'The', startMs: 400, endMs: 850, probability: 1),
            TranscriptWord(text: 'background', startMs: 1000, endMs: 1900, probability: 1),
            TranscriptWord(text: 'pipeline', startMs: 2000, endMs: 2900, probability: 1),
            TranscriptWord(text: 'worker', startMs: 3000, endMs: 3800, probability: 1),
            TranscriptWord(text: 'completed', startMs: 3900, endMs: 4900, probability: 1),
            TranscriptWord(text: 'the', startMs: 5000, endMs: 5200, probability: 1),
            TranscriptWord(text: 'test.', startMs: 5300, endMs: 6100, probability: 1),
          ];
          final transcriptText = words.map((word) => word.text).join(' ');
          final transcript = CutawanTranscript(
            schemaVersion: CutawanTranscript.currentSchemaVersion,
            language: 'en',
            text: transcriptText,
            sourceDurationMs: source.durationMs,
            createdAtUtc: DateTime.now().toUtc(),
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
            whisperModelId: _engineId,
          );
          await repository.saveTranscript(project.id, transcript);

          // Avoid model downloads and paid services; the process-death test is
          // about durable orchestration, not fresh transcription accuracy.
          final transcriptionFingerprint = jobs.stageFingerprint(
            sourceSha256: sourceSha256,
            stage: 'transcribing',
            configuration: '$_engineId-word-timestamps-v1',
          );
          await jobs.saveCheckpoint(
            project.id,
            stage: 'transcribing',
            fingerprint: transcriptionFingerprint,
            artifactPaths: const <String>['transcript.json'],
          );

          final profile = await ProcessingDiscoveryExecutionProfile.load();
          await marker.writeAsString(
            jsonEncode(<String, Object?>{
              'schemaVersion': 1,
              'lifecycleMode': _lifecycleMode,
              'projectId': project.id,
              'sourceSha256': sourceSha256,
              'expectedEngineId': _engineId,
              'discoveryExecutionProfile': profile,
              'fixturePath': fixture.path,
              'nativeRenderState': 'armed',
              'expiresAtEpochMs':
                  DateTime.now().add(const Duration(minutes: 8)).millisecondsSinceEpoch,
            }),
            flush: true,
          );

          await const ProcessingPipelineWorkScheduler().scheduleAndWait(
            repository: repository,
            projectId: project.id,
            sourceSha256: sourceSha256,
            expectedEngineId: _engineId,
            discoveryExecutionProfile: profile,
          );
          throw StateError(
            'The $_lifecycleMode gate was not reached; the first pipeline run completed unexpectedly.',
          );
        }

        final decoded = jsonDecode(await marker.readAsString());
        if (decoded is! Map<String, dynamic> ||
            decoded['schemaVersion'] != 1 ||
            decoded['lifecycleMode'] != _lifecycleMode ||
            decoded['projectId'] is! String ||
            decoded['sourceSha256'] is! String ||
            decoded['expectedEngineId'] != _engineId ||
            decoded['discoveryExecutionProfile'] is! Map ||
            decoded['fixturePath'] is! String ||
            decoded['nativeRenderState'] is! String) {
          throw const FormatException('Native lifecycle recovery marker is malformed.');
        }
        final projectId = decoded['projectId'] as String;
        final sourceSha256 = decoded['sourceSha256'] as String;
        final profile = Map<String, Object?>.from(
          decoded['discoveryExecutionProfile'] as Map,
        );
        final project = await repository.load(projectId);
        if (project == null) {
          throw StateError('The $_lifecycleMode project was not persisted.');
        }
        if (DateTime.now().millisecondsSinceEpoch >
            (decoded['expiresAtEpochMs'] as num).toInt()) {
          throw StateError('The $_lifecycleMode recovery marker expired.');
        }

        final recoveryResult =
            await const ProcessingPipelineWorkScheduler().scheduleAndWait(
          repository: repository,
          projectId: projectId,
          sourceSha256: sourceSha256,
          expectedEngineId: _engineId,
          discoveryExecutionProfile: profile,
        );

        final recoveredMarker = jsonDecode(await marker.readAsString())
            as Map<String, dynamic>;
        final completedProject = await repository.load(projectId);
        final transcript = await repository.loadTranscript(projectId);
        final candidates = await repository.loadCandidates(projectId);
        final receipt = await repository.loadDiscoveryReceipt(projectId);
        final reframe = await repository.loadReframePlan(projectId);
        final exportRecords = await repository.loadExportRecords(projectId);
        final manifest = await repository.loadExportManifest(projectId);
        if (recoveredMarker['nativeRenderState'] != 'resumed') {
          throw StateError(
            'Media3 did not resume the same durable native render after $_lifecycleMode: '
            '${recoveredMarker['nativeRenderState']}.',
          );
        }
        if (completedProject == null ||
            completedProject.job.status != ProjectJobStatus.completed ||
            completedProject.job.stage != 'complete' ||
            completedProject.job.progress != 1 ||
            transcript == null ||
            !transcript.wordTimingReliable ||
            candidates == null ||
            candidates.candidates.length != 1 ||
            receipt == null ||
            reframe == null ||
            exportRecords.length != 1 ||
            manifest == null ||
            manifest['exportedCount'] != 1 ||
            (manifest['newlyRenderedCount'] as num? ?? -1) +
                    (manifest['reusedCount'] as num? ?? -1) !=
                1 ||
            recoveryResult.candidatesCount != 1 ||
            recoveryResult.exportedCount + recoveryResult.skippedCount != 1) {
          throw StateError(
            'The pipeline did not recover to one completed, validated export after process death.',
          );
        }

        final firstExport = exportRecords.single;
        final subtitleSrt = firstExport['subtitleSrtPath'];
        final subtitleAss = firstExport['subtitleAssPath'];
        if (firstExport['validated'] != true ||
            firstExport['fullyDecodeValidated'] != true ||
            firstExport['decodedVideoBuffers'] is! num ||
            (firstExport['decodedVideoBuffers'] as num) <= 0 ||
            subtitleSrt is! String ||
            subtitleAss is! String ||
            !await File(subtitleSrt).exists() ||
            !await File(subtitleAss).exists()) {
          throw StateError(
            'The recovered render is missing full-decode evidence or caption sidecars.',
          );
        }

        // Re-enter the same completed unique work. It must reuse the exact
        // saved export record, never append another record or change its hash.
        final recordSnapshot = jsonEncode(firstExport);
        final replay = await const ProcessingPipelineWorkScheduler().scheduleAndWait(
          repository: repository,
          projectId: projectId,
          sourceSha256: sourceSha256,
          expectedEngineId: _engineId,
          discoveryExecutionProfile: profile,
        );
        final replayRecords = await repository.loadExportRecords(projectId);
        final replayManifest = await repository.loadExportManifest(projectId);
        if (replay.exportedCount != 0 ||
            replay.skippedCount != 1 ||
            replayRecords.length != 1 ||
            jsonEncode(replayRecords.single) != recordSnapshot ||
            replayManifest?['newlyRenderedCount'] != 0 ||
            replayManifest?['reusedCount'] != 1) {
          throw StateError(
            'The recovered pipeline replay duplicated or rewrote its durable export.',
          );
        }

        final transcriptFingerprint = jobs.transcriptFingerprint(
          sourceSha256: sourceSha256,
          transcriptPayload: transcript.toJson(),
        );
        final discoveryFingerprint = jobs.stageFingerprint(
          sourceSha256: sourceSha256,
          stage: 'discovering',
          configuration: ProcessingDiscoveryStageService.stageConfiguration(
            project,
            profile,
            transcriptFingerprint: transcriptFingerprint,
          ),
        );
        final checkpoints = <String, bool>{
          'inspecting': await jobs.hasCheckpoint(
            projectId,
            stage: 'inspecting',
            fingerprint: jobs.stageFingerprint(
              sourceSha256: sourceSha256,
              stage: 'inspecting',
              configuration: 'android-media-metadata-v1',
            ),
          ),
          'transcribing': await jobs.hasCheckpoint(
            projectId,
            stage: 'transcribing',
            fingerprint: jobs.stageFingerprint(
              sourceSha256: sourceSha256,
              stage: 'transcribing',
              configuration: '$_engineId-word-timestamps-v1',
            ),
          ),
          'discovering': await jobs.hasCheckpoint(
            projectId,
            stage: 'discovering',
            fingerprint: discoveryFingerprint,
          ),
          'reframing': await jobs.hasCheckpoint(
            projectId,
            stage: 'reframing',
            fingerprint: jobs.stageFingerprint(
              sourceSha256: sourceSha256,
              stage: 'reframing',
              configuration:
                  ProcessingStageWorkScheduler.reframeStageConfiguration(project),
            ),
          ),
        };
        if (checkpoints.values.any((value) => !value)) {
          throw StateError(
            'One or more $_lifecycleMode recovery checkpoints were lost: $checkpoints',
          );
        }

        final fixture = File(decoded['fixturePath'] as String);
        await repository.delete(projectId);
        if (await fixture.exists()) await fixture.delete();
        if (await marker.exists()) await marker.delete();
        return <String, Object?>{
          'projectId': projectId,
          'nativeRenderResumed': true,
          'replayExportedCount': replay.exportedCount,
          'replaySkippedCount': replay.skippedCount,
          'exportRecordCount': replayRecords.length,
          'manifestNewlyRenderedCount': replayManifest?['newlyRenderedCount'],
          'manifestReusedCount': replayManifest?['reusedCount'],
        };
      });

      expect(result, isNotNull);
      expect(result!['nativeRenderResumed'], isTrue);
      expect(result['replayExportedCount'], 0);
      expect(result['replaySkippedCount'], 1);
      expect(result['exportRecordCount'], 1);
      expect(result['manifestNewlyRenderedCount'], 0);
      expect(result['manifestReusedCount'], 1);
    },
    timeout: const Timeout(Duration(minutes: 12)),
  );
}
