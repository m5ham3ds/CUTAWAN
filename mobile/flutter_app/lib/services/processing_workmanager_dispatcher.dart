import 'dart:ui' show DartPluginRegistrant;

import 'package:cutawan_media_bridge/cutawan_media_bridge.dart';
import 'package:workmanager/workmanager.dart';

import 'local_project_repository.dart';
import 'processing_discovery_stage_service.dart';
import 'processing_discovery_work_scheduler.dart';
import 'processing_stage_work_scheduler.dart';
import 'processing_pipeline_work_scheduler.dart';

const cutawanMediaBridgeRegistrationTaskName = 'cutawan.media_bridge.verify.v1';

@pragma('vm:entry-point')
void cutawanWorkmanagerDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    DartPluginRegistrant.ensureInitialized();
    if (taskName == cutawanMediaBridgeRegistrationTaskName) {
      final registration = await CutawanMediaBridge.verifyRegistration();
      if (registration['registered'] != true) {
        throw StateError('CUTAWAN media bridge is not registered in the headless engine.');
      }
      return true;
    }
    if (taskName == ProcessingPipelineWorkScheduler.taskName) {
      await ProcessingPipelineWorkScheduler.executeTask(inputData);
      return true;
    }
    if (taskName == ProcessingStageWorkScheduler.transcriptionTaskName) {
      await ProcessingStageWorkScheduler.executeTranscriptionTask(inputData);
      return true;
    }
    if (taskName == ProcessingStageWorkScheduler.reframeTaskName) {
      await ProcessingStageWorkScheduler.executeReframeTask(inputData);
      return true;
    }
    if (taskName == ProcessingStageWorkScheduler.mediaBridgeSmokeTaskName) {
      await ProcessingStageWorkScheduler.executeMediaBridgeSmokeTask(inputData);
      return true;
    }
    if (taskName != ProcessingDiscoveryWorkScheduler.taskName) {
      // Unknown tasks must not be retried forever.
      return true;
    }
    final data = inputData;
    final projectId = data?['projectId'];
    final sourceSha256 = data?['sourceSha256'];
    final profileJson = data?['executionProfileJson'];
    if (projectId is! String ||
        sourceSha256 is! String ||
        profileJson is! String ||
        !RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(projectId)) {
      throw const FormatException('WorkManager discovery input is malformed.');
    }

    await ProcessingDiscoveryStageService(
      repository: LocalProjectRepository(),
    ).run(
      projectId: projectId,
      sourceSha256: sourceSha256,
      expectedExecutionProfileJson: profileJson,
    );
    return true;
  });
}
