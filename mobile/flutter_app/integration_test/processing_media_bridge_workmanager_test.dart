import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import 'package:cutawan_mobile/domain/clip_preferences.dart';
import 'package:cutawan_mobile/domain/project_contract.dart';
import 'package:cutawan_mobile/services/android_video_picker.dart';
import 'package:cutawan_mobile/services/local_project_repository.dart';
import 'package:cutawan_mobile/services/processing_stage_work_scheduler.dart';
import 'package:cutawan_mobile/services/processing_workmanager_dispatcher.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'WorkManager headless engine inspects video, extracts audio and analyzes framing',
    (tester) async {
      final completed = await tester.runAsync(() async {
        await Workmanager().initialize(cutawanWorkmanagerDispatcher);
        final asset = await rootBundle.load(
          'assets/testdata/media-bridge-workmanager.mp4',
        );
        final temporaryDirectory = await getTemporaryDirectory();
        final fixture = File(
          temporaryDirectory.path +
              Platform.pathSeparator +
              'cutawan-media-bridge-workmanager-fixture.mp4',
        );
        await fixture.writeAsBytes(
          asset.buffer.asUint8List(),
          flush: true,
        );

        final sourceUri = Uri.file(fixture.path).toString();
        final source = await AndroidVideoPicker.inspectVideo(sourceUri);
        if (source.durationMs < 1800 ||
            source.width != 160 ||
            source.height != 120) {
          throw StateError(
            'Generated media-bridge fixture metadata is unexpected.',
          );
        }
        final sourceSha256 =
            await AndroidVideoPicker.fingerprintVideo(sourceUri);

        final repository = LocalProjectRepository();
        final project = CutawanProject.create(
          source: source,
          preferences: const ClipPreferences(
            requestedClipCount: 1,
            captionsEnabled: false,
          ),
          now: DateTime.now().toUtc(),
        );
        try {
          await repository.save(project);
          final workName = 'cutawan-media-bridge-smoke-' + project.id;
          await Workmanager().registerOneOffTask(
            workName,
            ProcessingStageWorkScheduler.mediaBridgeSmokeTaskName,
            inputData: <String, dynamic>{
              'projectId': project.id,
              'sourceSha256': sourceSha256,
            },
            existingWorkPolicy: ExistingWorkPolicy.replace,
            tag: 'cutawan-media-bridge-smoke-' + project.id,
          );

          WorkState? terminalState;
          for (var attempt = 0; attempt < 80; attempt++) {
            final info = await Workmanager().getWorkInfo(workName);
            if (info?.state == WorkState.succeeded ||
                info?.state == WorkState.failed ||
                info?.state == WorkState.cancelled) {
              terminalState = info?.state;
              break;
            }
            await Future<void>.delayed(const Duration(milliseconds: 500));
          }
          if (terminalState != WorkState.succeeded) {
            final saved = await repository.load(project.id);
            throw StateError(
              'Headless media bridge work did not succeed: ' +
                  terminalState.toString() +
                  '; ' +
                  (saved?.job.stage ?? 'missing project state') +
                  '.',
            );
          }

          final saved = await repository.load(project.id);
          final reframe = await repository.loadReframePlan(project.id);
          if (saved?.job.stage != 'headless_media_bridge_verified' ||
              reframe == null) {
            throw StateError(
              'Headless worker completed without inspection, audio and reframe evidence.',
            );
          }
          reframe.validate();
          return true;
        } finally {
          await repository.delete(project.id);
          if (await fixture.exists()) await fixture.delete();
        }
      });

      expect(completed, isTrue);
    },
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
