import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:cutawan_mobile/domain/clip_preferences.dart';
import 'package:cutawan_mobile/domain/project_contract.dart';
import 'package:cutawan_mobile/domain/transcript_contract.dart';
import 'package:cutawan_mobile/services/local_project_repository.dart';
import 'package:cutawan_mobile/services/processing_job_service.dart';
import 'package:cutawan_mobile/services/processing_transcription_stage_service.dart';

void main() {
  late Directory root;
  late LocalProjectRepository repository;
  late CutawanProject project;
  late CutawanTranscript transcript;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('cutawan-transcription-stage-');
    repository = LocalProjectRepository(rootDirectory: root);
    final now = DateTime.utc(2026, 12, 4, 4);
    project = CutawanProject.create(
      source: VideoAssetMetadata(
        uri: 'content://media/external/video/media/9902',
        displayName: 'transcription-stage.mp4',
        mimeType: 'video/mp4',
        sizeBytes: 250000,
        durationMs: 10000,
        width: 1920,
        height: 1080,
        rotationDegrees: 0,
        importedAtUtc: now,
      ),
      preferences: const ClipPreferences(
        requestedClipCount: 1,
        durationMode: ClipDurationMode.custom,
        customMinimumSeconds: 5,
        customMaximumSeconds: 10,
        captionsEnabled: false,
      ),
      now: now,
    );
    transcript = CutawanTranscript(
      schemaVersion: CutawanTranscript.currentSchemaVersion,
      language: 'en',
      text: 'Hello world',
      sourceDurationMs: project.source.durationMs,
      createdAtUtc: now,
      segments: const [
        TranscriptSegment(
          text: 'Hello world',
          startMs: 0,
          endMs: 3000,
          words: [
            TranscriptWord(text: 'Hello', startMs: 0, endMs: 1200, probability: 0.95),
            TranscriptWord(text: 'world', startMs: 1500, endMs: 2800, probability: 0.94),
          ],
        ),
      ],
      audioEnergy: const [],
      visualSamples: const [],
      wordTimingReliable: true,
      whisperModelId: 'base',
    );
    await repository.save(project);
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  test('maps selected engine keys to persisted provider model identities', () {
    expect(
      ProcessingTranscriptionStageService.transcriptModelIdForEngine('whisper-base'),
      'base',
    );
    expect(
      ProcessingTranscriptionStageService.transcriptModelIdForEngine('deepgram:nova-3'),
      'deepgram:nova-3',
    );
    expect(
      ProcessingTranscriptionStageService.transcriptModelIdForEngine(' test-engine '),
      'test-engine',
    );
    expect(
      () => ProcessingTranscriptionStageService.transcriptModelIdForEngine('deepgram:  '),
      throwsFormatException,
    );
  });

  test('persists transcript and ordered progress updates', () async {
    final progress = <int>[];
    final stages = <String>[];
    final service = ProcessingTranscriptionStageService(
      repository: repository,
      engineResolver: () async => 'whisper-base',
      runner: ({
        required project,
        required engineId,
        onProgress,
        onStage,
      }) async {
        expect(project.source.displayName, 'transcription-stage.mp4');
        expect(engineId, 'whisper-base');
        onStage?.call('extracting', null);
        onProgress?.call(40);
        onStage?.call('transcribing', 100);
        return transcript;
      },
    );
    final result = await service.run(
      projectId: project.id,
      expectedEngineId: 'whisper-base',
      onProgress: progress.add,
      onStage: (stage, _) => stages.add(stage),
    );
    expect(result.engineId, 'whisper-base');
    expect(result.engineLabel, 'Whisper المحلي');
    expect(result.transcript.text, 'Hello world');
    expect(progress, [40]);
    expect(stages, ['extracting', 'transcribing']);
    final saved = await repository.loadTranscript(project.id);
    expect(saved, isNotNull);
    expect(saved!.wordTimingReliable, isTrue);
    final savedProject = await repository.load(project.id);
    expect(savedProject!.job.status, ProjectJobStatus.running);
    expect(savedProject.job.stage, 'transcribing');
    expect(savedProject.job.progress, 0.32);
  });

  test('rejects an engine change after fingerprinting', () async {
    var called = false;
    final service = ProcessingTranscriptionStageService(
      repository: repository,
      engineResolver: () async => 'deepgram:nova-3',
      runner: ({
        required project,
        required engineId,
        onProgress,
        onStage,
      }) async {
        called = true;
        return transcript;
      },
    );
    await expectLater(
      service.run(projectId: project.id, expectedEngineId: 'whisper-base'),
      throwsA(isA<StateError>()),
    );
    expect(called, isFalse);
    expect(await repository.loadTranscript(project.id), isNull);
    final savedProject = await repository.load(project.id);
    expect(savedProject!.job.status, ProjectJobStatus.failed);
    expect(savedProject.job.stage, 'failed_transcribing');
  });

  test('does not save a result after cancellation is requested', () async {
    final service = ProcessingTranscriptionStageService(
      repository: repository,
      engineResolver: () async => 'whisper-base',
      runner: ({
        required project,
        required engineId,
        onProgress,
        onStage,
      }) async {
        await ProcessingJobService(repository: repository).cancel(project.id);
        return transcript;
      },
    );
    await expectLater(
      service.run(projectId: project.id, expectedEngineId: 'whisper-base'),
      throwsA(isA<ProcessingCancelled>()),
    );
    expect(await repository.loadTranscript(project.id), isNull);
    final savedProject = await repository.load(project.id);
    expect(savedProject!.job.status, ProjectJobStatus.cancelled);
    expect(savedProject.job.cancelRequested, isTrue);
  });
}
