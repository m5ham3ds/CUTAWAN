import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:workmanager/workmanager.dart';

import 'package:cutawan_mobile/domain/clip_preferences.dart';
import 'package:cutawan_mobile/domain/project_contract.dart';
import 'package:cutawan_mobile/domain/transcript_contract.dart';
import 'package:cutawan_mobile/services/local_project_repository.dart';
import 'package:cutawan_mobile/services/processing_discovery_execution_profile.dart';
import 'package:cutawan_mobile/services/processing_discovery_work_scheduler.dart';
import 'package:cutawan_mobile/services/processing_workmanager_dispatcher.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'WorkManager runs discovery in a headless Flutter engine and persists its result',
    (tester) async {
      final completed = await tester.runAsync(() async {
        await Workmanager().initialize(cutawanWorkmanagerDispatcher);

        const registrationWorkName =
            'cutawan-media-bridge-headless-registration-integration';
        await Workmanager().registerOneOffTask(
          registrationWorkName,
          cutawanMediaBridgeRegistrationTaskName,
          existingWorkPolicy: ExistingWorkPolicy.replace,
        );
        var registrationSucceeded = false;
        for (var attempt = 0; attempt < 80; attempt++) {
          final registrationInfo =
              await Workmanager().getWorkInfo(registrationWorkName);
          if (registrationInfo?.state == WorkState.succeeded) {
            registrationSucceeded = true;
            break;
          }
          if (registrationInfo?.state == WorkState.failed ||
              registrationInfo?.state == WorkState.cancelled) {
            throw StateError(
              'The media bridge registration task did not complete: '
              '${registrationInfo?.state}.',
            );
          }
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
        if (!registrationSucceeded) {
          throw StateError(
            'The media bridge was not verified in the WorkManager headless engine.',
          );
        }

        final repository = LocalProjectRepository();
        final now = DateTime.now().toUtc();
        final project = CutawanProject.create(
          source: VideoAssetMetadata(
            uri: 'content://media/external/video/media/991234',
            displayName: 'workmanager-discovery-smoke.mp4',
            mimeType: 'video/mp4',
            sizeBytes: 500000,
            durationMs: 6000,
            width: 1920,
            height: 1080,
            rotationDegrees: 0,
            importedAtUtc: now,
          ),
          preferences: const ClipPreferences(
            requestedClipCount: 1,
            durationMode: ClipDurationMode.custom,
            customMinimumSeconds: 5,
            customMaximumSeconds: 6,
            captionsEnabled: false,
          ),
          now: now,
        );
        const sourceSha =
            'cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc';
        final transcript = CutawanTranscript(
          schemaVersion: CutawanTranscript.currentSchemaVersion,
          language: 'en',
          text: 'One two three four five six seven eight.',
          sourceDurationMs: project.source.durationMs,
          createdAtUtc: now,
          segments: const [
            TranscriptSegment(
              text: 'One two three four five six seven eight.',
              startMs: 0,
              endMs: 5500,
              words: [
                TranscriptWord(text: 'One', startMs: 0, endMs: 500, probability: 0.95),
                TranscriptWord(text: 'two', startMs: 700, endMs: 1200, probability: 0.95),
                TranscriptWord(text: 'three', startMs: 1400, endMs: 1900, probability: 0.95),
                TranscriptWord(text: 'four', startMs: 2100, endMs: 2600, probability: 0.95),
                TranscriptWord(text: 'five', startMs: 2800, endMs: 3300, probability: 0.95),
                TranscriptWord(text: 'six', startMs: 3500, endMs: 4000, probability: 0.95),
                TranscriptWord(text: 'seven', startMs: 4200, endMs: 4700, probability: 0.95),
                TranscriptWord(text: 'eight.', startMs: 4900, endMs: 5400, probability: 0.95),
              ],
            ),
          ],
          audioEnergy: const [],
          visualSamples: const [],
          wordTimingReliable: true,
          whisperModelId: 'whisper-base',
        );

        try {
          await repository.save(project);
          await repository.saveTranscript(project.id, transcript);
          final profile = await ProcessingDiscoveryExecutionProfile.load();
          final receipt =
              await const ProcessingDiscoveryWorkScheduler().scheduleAndWait(
            repository: repository,
            projectId: project.id,
            sourceSha256: sourceSha,
            executionProfile: profile,
          );

          final candidates = await repository.loadCandidates(project.id);
          final storedReceipt =
              await repository.loadDiscoveryReceipt(project.id);
          final savedProject = await repository.load(project.id);
          if (candidates == null ||
              candidates.candidates.isEmpty ||
              candidates.candidates.length != receipt.candidateCount ||
              storedReceipt == null ||
              storedReceipt['sourceSha256'] != sourceSha ||
              savedProject?.job.stage != 'discovery_ready_for_resume') {
            throw StateError(
              'The WorkManager worker did not persist a complete discovery result.',
            );
          }
          return receipt;
        } finally {
          await repository.delete(project.id);
        }
      });

      expect(completed, isNotNull);
      expect(completed!.candidateCount, greaterThan(0));
    },
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
