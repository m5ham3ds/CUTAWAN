import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:cutawan_mobile/domain/clip_preferences.dart';
import 'package:cutawan_mobile/domain/project_contract.dart';
import 'package:cutawan_mobile/domain/reframe_contract.dart';
import 'package:cutawan_mobile/services/local_project_repository.dart';
import 'package:cutawan_mobile/services/processing_job_service.dart';
import 'package:cutawan_mobile/services/processing_reframe_stage_service.dart';

void main() {
  late Directory root;
  late LocalProjectRepository repository;
  late CutawanProject project;
  late DateTime now;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('cutawan-reframe-stage-');
    repository = LocalProjectRepository(rootDirectory: root);
    now = DateTime.utc(2026, 12, 4, 4);
    project = CutawanProject.create(
      source: VideoAssetMetadata(
        uri: 'content://media/external/video/media/9903',
        displayName: 'reframe-stage.mp4',
        mimeType: 'video/mp4',
        sizeBytes: 250000,
        durationMs: 10000,
        width: 1920,
        height: 1080,
        rotationDegrees: 90,
        importedAtUtc: now,
      ),
      preferences: const ClipPreferences(
        requestedClipCount: 1,
        aspectRatio: ClipAspectRatio.portrait916,
        captionsEnabled: false,
      ),
      now: now,
    );
    await repository.save(project);
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  ReframePlan safePlan(int durationMs, double aspectRatio) => ReframePlan(
        schemaVersion: ReframePlan.currentSchemaVersion,
        sourceDurationMs: durationMs,
        aspectRatio: aspectRatio,
        shots: [
          ReframeShot(
            startMs: 0,
            endMs: durationMs,
            mode: 'fit',
            confidence: 1,
          ),
        ],
        focusTrack: null,
        fallbackReason: 'Test safe full-frame fallback',
        engine: 'reframe-stage-test',
      );

  test('computes rotated source geometry and persists a validated plan', () async {
    var receivedWidth = 0;
    var receivedHeight = 0;
    var receivedRatio = 0.0;
    final service = ProcessingReframeStageService(
      repository: repository,
      analyzer: ({
        required sourceUri,
        required sourceDurationMs,
        required sourceWidth,
        required sourceHeight,
        required targetAspectRatio,
      }) async {
        expect(sourceUri, project.source.uri);
        receivedWidth = sourceWidth;
        receivedHeight = sourceHeight;
        receivedRatio = targetAspectRatio;
        return safePlan(sourceDurationMs, targetAspectRatio);
      },
    );

    final plan = await service.run(projectId: project.id);

    expect(receivedWidth, 1080);
    expect(receivedHeight, 1920);
    expect(receivedRatio, 9 / 16);
    expect(plan.shots.single.mode, 'fit');
    final saved = await repository.loadReframePlan(project.id);
    expect(saved, isNotNull);
    expect(saved!.sourceDurationMs, project.source.durationMs);
    expect(saved.aspectRatio, 9 / 16);
  });

  test('does not persist analysis after a cancellation request', () async {
    final service = ProcessingReframeStageService(
      repository: repository,
      analyzer: ({
        required sourceUri,
        required sourceDurationMs,
        required sourceWidth,
        required sourceHeight,
        required targetAspectRatio,
      }) async {
        await ProcessingJobService(repository: repository).cancel(project.id);
        return safePlan(sourceDurationMs, targetAspectRatio);
      },
    );

    await expectLater(
      service.run(projectId: project.id),
      throwsA(isA<ProcessingCancelled>()),
    );
    expect(await repository.loadReframePlan(project.id), isNull);
    final saved = await repository.load(project.id);
    expect(saved!.job.status, ProjectJobStatus.cancelled);
    expect(saved.job.cancelRequested, isTrue);
  });
}
