import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:cutawan_mobile/domain/clip_candidate.dart';
import 'package:cutawan_mobile/domain/clip_preferences.dart';
import 'package:cutawan_mobile/domain/project_contract.dart';
import 'package:cutawan_mobile/domain/transcript_contract.dart';
import 'package:cutawan_mobile/services/local_project_repository.dart';
import 'package:cutawan_mobile/services/processing_discovery_execution_profile.dart';
import 'package:cutawan_mobile/services/processing_discovery_stage_service.dart';
import 'package:cutawan_mobile/services/processing_job_service.dart';

void main() {
  late Directory root;
  late LocalProjectRepository repository;
  late CutawanProject project;
  late CutawanTranscript transcript;

  const sourceSha =
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  final profile = <String, Object?>{
    'schemaVersion': 3,
    'taskTool': 'auto',
    'provider': 'openAi',
    'selectedModelId': 'test-model',
    'cloudTextConsent': false,
    'localModel': <String, Object?>{
      'id': 'qwen-test',
      'revision': 'pinned-revision',
      'sha256': 'b'.padRight(64, 'b'),
      'installed': false,
    },
  };

  CandidateSet makeCandidates(DateTime now, int durationMs) => CandidateSet(
        schemaVersion: CandidateSet.currentSchemaVersion,
        sourceDurationMs: durationMs,
        createdAtUtc: now,
        candidates: const [
          ClipCandidate(
            id: 'clip_discovery_1',
            startMs: 0,
            endMs: 3000,
            score: 82,
            title: 'Deterministic title',
            hook: 'Deterministic hook',
            summary: 'Evidence-based summary',
            explanations: ['Word timing evidence'],
            transcriptText: 'Hello world',
            averageAudioEnergy: 0,
            peakVisualChange: 0,
          ),
        ],
        transcriptEvidence: true,
        audioEvidence: false,
        visualEvidence: false,
        rankingEngine: 'discovery-stage-test',
      );

  setUp(() async {
    root = await Directory.systemTemp.createTemp('cutawan-discovery-stage-');
    repository = LocalProjectRepository(rootDirectory: root);
    final now = DateTime.utc(2026, 12, 3, 12);
    final source = VideoAssetMetadata(
      uri: 'content://media/external/video/media/9901',
      displayName: 'discovery-stage.mp4',
      mimeType: 'video/mp4',
      sizeBytes: 200000,
      durationMs: 10000,
      width: 1920,
      height: 1080,
      rotationDegrees: 0,
      importedAtUtc: now,
    );
    project = CutawanProject.create(
      source: source,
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
      sourceDurationMs: source.durationMs,
      createdAtUtc: now,
      segments: const [
        TranscriptSegment(
          text: 'Hello world',
          startMs: 0,
          endMs: 3000,
          words: [
            TranscriptWord(
              text: 'Hello',
              startMs: 0,
              endMs: 1200,
              probability: 0.95,
            ),
            TranscriptWord(
              text: 'world',
              startMs: 1500,
              endMs: 2800,
              probability: 0.94,
            ),
          ],
        ),
      ],
      audioEnergy: const [],
      visualSamples: const [],
      wordTimingReliable: true,
      whisperModelId: 'whisper-base',
    );
    await repository.save(project);
    await repository.saveTranscript(project.id, transcript);
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  test(
    'background discovery persists deterministic candidates and a resumable checkpoint when annotation fails',
    () async {
      final jobs = ProcessingJobService(
        repository: repository,
        fingerprintVideo: (_) async => sourceSha,
        hasActiveBackgroundRender: (_) async => false,
        backgroundDiscoveryState: (_) async => null,
      );
      final service = ProcessingDiscoveryStageService(
        repository: repository,
        jobs: jobs,
        profileLoader: () async => profile,
        candidateBuilder: (_, __) => makeCandidates(
          DateTime.utc(2026, 12, 3, 12),
          project.source.durationMs,
        ),
        annotationRunner: (_) async => throw StateError('Optional model offline'),
      );

      final receipt = await service.run(
        projectId: project.id,
        sourceSha256: sourceSha,
        expectedExecutionProfileJson: ProcessingDiscoveryExecutionProfile.encode(profile),
      );

      expect(receipt.candidateCount, 1);
      expect(receipt.annotationWarningType, 'StateError');
      expect(receipt.modelUsedLabel, 'deterministic evidence ranking');

      final saved = await repository.loadCandidates(project.id);
      expect(saved, isNotNull);
      expect(saved!.candidates.single.id, 'clip_discovery_1');
      expect(saved.candidates.single.title, 'Deterministic title');

      final storedReceipt = await repository.loadDiscoveryReceipt(project.id);
      expect(storedReceipt, isNotNull);
      expect(storedReceipt!['fingerprint'], receipt.fingerprint);
      expect(storedReceipt['sourceSha256'], sourceSha);
      expect(storedReceipt['executionProfileJson'],
          ProcessingDiscoveryExecutionProfile.encode(profile));

      expect(
        await jobs.hasCheckpoint(
          project.id,
          stage: 'discovering',
          fingerprint: receipt.fingerprint,
        ),
        isTrue,
      );
      final savedProject = await repository.load(project.id);
      expect(savedProject!.job.status, ProjectJobStatus.running);
      expect(savedProject.job.stage, 'discovery_ready_for_resume');
      expect(savedProject.job.progress, 0.51);
    },
  );

  test('queued discovery refuses to run with a changed execution profile', () async {
    final changedProfile = <String, Object?>{
      ...profile,
      'selectedModelId': 'different-model',
    };
    final service = ProcessingDiscoveryStageService(
      repository: repository,
      profileLoader: () async => changedProfile,
      candidateBuilder: (_, __) =>
          makeCandidates(DateTime.utc(2026, 12, 3, 12), project.source.durationMs),
    );

    await expectLater(
      service.run(
        projectId: project.id,
        sourceSha256: sourceSha,
        expectedExecutionProfileJson:
            ProcessingDiscoveryExecutionProfile.encode(profile),
      ),
      throwsA(isA<StateError>()),
    );

    final savedProject = await repository.load(project.id);
    expect(savedProject!.job.status, ProjectJobStatus.failed);
    expect(savedProject.job.stage, 'failed_discovering_background');
    expect(await repository.loadCandidates(project.id), isNull);
    expect(await repository.loadDiscoveryReceipt(project.id), isNull);
  });

  test('discovery receipt round-trips and rejects a malformed fingerprint', () {
    final receipt = ProcessingDiscoveryStageReceipt(
      fingerprint: sourceSha,
      sourceSha256: sourceSha,
      executionProfileJson: ProcessingDiscoveryExecutionProfile.encode(profile),
      candidateCount: 1,
      modelUsedLabel: 'deterministic evidence ranking',
    );
    expect(
      ProcessingDiscoveryStageReceipt.fromJson(receipt.toJson()).fingerprint,
      sourceSha,
    );
    expect(
      () => ProcessingDiscoveryStageReceipt.fromJson({
        ...receipt.toJson(),
        'fingerprint': 'invalid',
      }),
      throwsFormatException,
    );
  });
}
