import 'package:flutter_test/flutter_test.dart';

import 'package:cutawan_mobile/domain/clip_preferences.dart';
import 'package:cutawan_mobile/domain/project_contract.dart';
import 'package:cutawan_mobile/services/processing_stage_work_scheduler.dart';

void main() {
  test('work names are stable and isolated by project and stage', () {
    expect(
      ProcessingStageWorkScheduler.transcriptionWorkName('project_01'),
      'cutawan-transcription-project_01',
    );
    expect(
      ProcessingStageWorkScheduler.reframeWorkName('project_01'),
      'cutawan-reframe-project_01',
    );
    expect(
      ProcessingStageWorkScheduler.transcriptionWorkName('project_01'),
      isNot(ProcessingStageWorkScheduler.reframeWorkName('project_01')),
    );
  });

  test('work names reject unsafe project identifiers', () {
    expect(
      () => ProcessingStageWorkScheduler.transcriptionWorkName('../project'),
      throwsFormatException,
    );
    expect(
      () => ProcessingStageWorkScheduler.reframeWorkName('project/id'),
      throwsFormatException,
    );
  });

  test('reframe checkpoint configuration tracks framing preferences', () {
    final now = DateTime.utc(2026, 12, 7);
    final source = VideoAssetMetadata(
      uri: 'content://media/external/video/media/1',
      displayName: 'source.mp4',
      mimeType: 'video/mp4',
      sizeBytes: 1024,
      durationMs: 10000,
      width: 1920,
      height: 1080,
      rotationDegrees: 0,
      importedAtUtc: now,
    );
    final portrait = CutawanProject.create(
      source: source,
      preferences: const ClipPreferences(
        aspectRatio: ClipAspectRatio.portrait916,
        captionsEnabled: false,
      ),
      now: now,
    );
    final landscape = portrait.copyWith(
      preferences: portrait.preferences.copyWith(
        aspectRatio: ClipAspectRatio.landscape169,
      ),
    );

    final portraitConfiguration =
        ProcessingStageWorkScheduler.reframeStageConfiguration(portrait);
    final landscapeConfiguration =
        ProcessingStageWorkScheduler.reframeStageConfiguration(landscape);

    expect(portraitConfiguration['aspectRatio'], 'portrait916');
    expect(landscapeConfiguration['aspectRatio'], 'landscape169');
    expect(portraitConfiguration, isNot(landscapeConfiguration));
  });
}
