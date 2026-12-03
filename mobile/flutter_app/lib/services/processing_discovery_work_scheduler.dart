import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:workmanager/workmanager.dart';

import '../domain/project_contract.dart';
import 'local_project_repository.dart';
import 'processing_cancellation.dart';

enum ProcessingBackgroundWorkState {
  scheduled,
  running,
  succeeded,
  failed,
  cancelled,
}

typedef ProcessingBackgroundProgress = void Function(double progress);

class ProcessingDiscoveryWorkScheduler {
  const ProcessingDiscoveryWorkScheduler();

  static const taskName = 'cutawan.processing.discover.v1';
  static const _foregroundNotificationId = 24108;

  static String uniqueWorkName(String projectId) {
    if (!RegExp(r'^[A-Za-z0-9_-]{1,160}$').hasMatch(projectId)) {
      throw const FormatException('Background discovery project ID is invalid.');
    }
    return 'cutawan-discovery-$projectId';
  }

  Future<ProcessingDiscoveryReceiptView> scheduleAndWait({
    required LocalProjectRepository repository,
    required String projectId,
    required String sourceSha256,
    required Map<String, Object?> executionProfile,
    ProcessingBackgroundProgress? onProgress,
  }) async {
    if (!Platform.isAndroid) {
      throw UnsupportedError('Durable CUTAWAN discovery is currently Android-only.');
    }
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(sourceSha256)) {
      throw const FormatException('Background discovery source SHA-256 is invalid.');
    }
    final profileJson = jsonEncode(executionProfile);
    if (utf8.encode(profileJson).length > 7000) {
      throw const FormatException(
        'Discovery execution profile exceeds the safe WorkManager input limit.',
      );
    }
    final project = await repository.load(projectId);
    if (project == null) {
      throw StateError('Cannot schedule discovery for a missing project.');
    }
    await repository.saveJobState(
      projectId,
      status: ProjectJobStatus.running,
      stage: 'discovering_background_queued',
      progress: 0.42,
      cancelRequested: false,
    );

    final uniqueName = uniqueWorkName(projectId);
    await Workmanager().registerOneOffTask(
      uniqueName,
      taskName,
      inputData: <String, dynamic>{
        'projectId': projectId,
        'sourceSha256': sourceSha256,
        'executionProfileJson': profileJson,
      },
      existingWorkPolicy: ExistingWorkPolicy.keep,
      tag: 'cutawan-discovery-$projectId',
      foregroundServiceConfig: ForegroundServiceConfig(
        notificationTitle: 'CUTAWAN',
        notificationText: 'Analyzing and ranking video moments',
        notificationChannelId: 'cutawan_discovery',
        notificationChannelName: 'CUTAWAN background processing',
        notificationId: _foregroundNotificationId,
        foregroundServiceType: ForegroundServiceType.dataSync,
      ),
    );

    var missingStateReads = 0;
    while (true) {
      final info = await Workmanager().getWorkInfo(uniqueName);
      if (info == null) {
        missingStateReads++;
        if (missingStateReads > 30) {
          throw StateError('Android WorkManager did not expose the scheduled discovery task.');
        }
        await Future<void>.delayed(const Duration(milliseconds: 400));
        continue;
      }
      missingStateReads = 0;
      switch (info.state) {
        case WorkState.scheduled:
        case WorkState.running:
          final current = await repository.load(projectId);
          if (current != null) onProgress?.call(current.job.progress);
          await Future<void>.delayed(const Duration(milliseconds: 700));
          break;
        case WorkState.succeeded:
          final receipt = await repository.loadDiscoveryReceipt(projectId);
          final candidates = await repository.loadCandidates(projectId);
          if (receipt == null ||
              candidates == null ||
              receipt['sourceSha256'] != sourceSha256 ||
              receipt['executionProfileJson'] != profileJson ||
              receipt['candidateCount'] != candidates.candidates.length) {
            throw StateError(
              'Background discovery completed without a matching durable candidate receipt.',
            );
          }
          return ProcessingDiscoveryReceiptView.fromJson(receipt);
        case WorkState.failed:
          final failedProject = await repository.load(projectId);
          final stage = failedProject?.job.stage ?? 'unknown stage';
          throw StateError('Background discovery failed ($stage).');
        case WorkState.cancelled:
          throw const ProcessingCancelled();
      }
    }
  }

  Future<ProcessingBackgroundWorkState?> stateForProject(String projectId) async {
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
    }
  }

  Future<bool> cancelDiscoveryForProject(String projectId) async {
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
}

class ProcessingDiscoveryReceiptView {
  const ProcessingDiscoveryReceiptView({
    required this.candidateCount,
    required this.modelUsedLabel,
    this.annotationWarningType,
  });

  final int candidateCount;
  final String modelUsedLabel;
  final String? annotationWarningType;

  factory ProcessingDiscoveryReceiptView.fromJson(Map<String, dynamic> json) {
    if (json['schemaVersion'] != 1 ||
        json['candidateCount'] is! num ||
        json['modelUsedLabel'] is! String) {
      throw const FormatException('Background discovery receipt is malformed.');
    }
    final warning = json['annotationWarningType'];
    if (warning != null && warning is! String) {
      throw const FormatException('Background discovery warning field is malformed.');
    }
    return ProcessingDiscoveryReceiptView(
      candidateCount: (json['candidateCount'] as num).toInt(),
      modelUsedLabel: json['modelUsedLabel'] as String,
      annotationWarningType: warning as String?,
    );
  }
}
