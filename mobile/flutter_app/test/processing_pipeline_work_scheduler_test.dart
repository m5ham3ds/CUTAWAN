import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:cutawan_mobile/services/processing_pipeline_work_scheduler.dart';

void main() {
  const sourceSha =
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

  test('pipeline work name is stable and isolated by project', () {
    expect(
      ProcessingPipelineWorkScheduler.uniqueWorkName('project_01'),
      'cutawan-pipeline-project_01',
    );
    expect(
      ProcessingPipelineWorkScheduler.uniqueWorkName('project_02'),
      isNot(ProcessingPipelineWorkScheduler.uniqueWorkName('project_01')),
    );
  });

  test('pipeline work name rejects unsafe project identifiers', () {
    expect(
      () => ProcessingPipelineWorkScheduler.uniqueWorkName('../project'),
      throwsFormatException,
    );
    expect(
      () => ProcessingPipelineWorkScheduler.uniqueWorkName('project/id'),
      throwsFormatException,
    );
  });

  test('input serializes identities and non-secret execution profile only', () {
    final profile = <String, Object?>{
      'schemaVersion': 3,
      'taskTool': 'auto',
      'provider': 'compatible',
      'selectedModelId': 'example-model',
      'providerKeyAvailable': true,
      'cloudTextConsent': true,
      'providerBaseUrlSha256': sourceSha,
    };

    final input = ProcessingPipelineWorkScheduler.buildInputData(
      projectId: 'project_01',
      sourceSha256: sourceSha,
      expectedEngineId: 'deepgram:nova-3',
      discoveryExecutionProfile: profile,
    );

    expect(input['projectId'], 'project_01');
    expect(input['sourceSha256'], sourceSha);
    expect(input['expectedEngineId'], 'deepgram:nova-3');
    expect(
      jsonDecode(input['discoveryExecutionProfileJson'] as String),
      profile,
    );
    expect(input.keys, {
      'projectId',
      'sourceSha256',
      'expectedEngineId',
      'discoveryExecutionProfileJson',
    });
  });

  test('input rejects invalid source fingerprint and engine identity', () {
    expect(
      () => ProcessingPipelineWorkScheduler.buildInputData(
        projectId: 'project_01',
        sourceSha256: 'not-a-sha',
        expectedEngineId: 'whisper-base',
        discoveryExecutionProfile: const {},
      ),
      throwsFormatException,
    );
    expect(
      () => ProcessingPipelineWorkScheduler.buildInputData(
        projectId: 'project_01',
        sourceSha256: sourceSha,
        expectedEngineId: 'engine\ninvalid',
        discoveryExecutionProfile: const {},
      ),
      throwsFormatException,
    );
  });

  test('input validates optional clip-scoped re-export identity', () {
    final input = ProcessingPipelineWorkScheduler.buildInputData(
      projectId: 'project_01',
      sourceSha256: sourceSha,
      expectedEngineId: 'whisper-base',
      discoveryExecutionProfile: const {},
      onlyClipId: 'clip_01',
    );
    expect(input['onlyClipId'], 'clip_01');
    expect(
      () => ProcessingPipelineWorkScheduler.buildInputData(
        projectId: 'project_01',
        sourceSha256: sourceSha,
        expectedEngineId: 'whisper-base',
        discoveryExecutionProfile: const {},
        onlyClipId: '../clip',
      ),
      throwsFormatException,
    );
  });

  test('input rejects execution profiles beyond the WorkManager payload budget', () {
    expect(
      () => ProcessingPipelineWorkScheduler.buildInputData(
        projectId: 'project_01',
        sourceSha256: sourceSha,
        expectedEngineId: 'whisper-base',
        discoveryExecutionProfile: {'large': 'x' * 7100},
      ),
      throwsFormatException,
    );
  });
}
