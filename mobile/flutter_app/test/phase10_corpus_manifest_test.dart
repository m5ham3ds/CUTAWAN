import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cutawan_mobile/tooling/phase10/corpus_manifest.dart';

const _reviewedAt = '2026-12-10T10:00:00.000Z';

Future<String> _writeFile(
  Directory root,
  String path,
  String contents,
) async {
  final file = File(
    '${root.path}${Platform.pathSeparator}${path.split('/').join(Platform.pathSeparator)}',
  );
  await file.parent.create(recursive: true);
  await file.writeAsString(contents);
  return sha256.convert(utf8.encode(contents)).toString();
}

Future<Map<String, Object?>> _manifest(Directory root) async {
  final fixtures = <Map<String, Object?>>[];
  var index = 0;
  for (final tag in phase10RequiredCorpusCoverageTags) {
    index++;
    final id = 'test-fixture-${index.toString().padLeft(2, '0')}';
    final language = tag.startsWith('arabic-')
        ? 'ar'
        : tag == 'no-audio-source'
            ? 'none'
            : 'en';
    final mediaPath = 'media/$id.bin';
    final rightsPath = 'rights/$id.txt';
    final editorialPath = 'references/$id-moments.json';
    final mediaSha = await _writeFile(root, mediaPath, 'test-media-$id');
    final rightsSha = await _writeFile(root, rightsPath, 'test-rights-$id');
    final editorialSha = await _writeFile(
      root,
      editorialPath,
      '{"testOnly":true,"moments":[]}',
    );

    Map<String, Object?>? transcript;
    if (language != 'none') {
      final transcriptPath = 'references/$id-transcript.json';
      final transcriptSha = await _writeFile(
        root,
        transcriptPath,
        '{"testOnly":true,"words":[]}',
      );
      transcript = <String, Object?>{
        'path': transcriptPath,
        'sha256': transcriptSha,
        'language': language,
        'reviewStatus': 'human-reviewed',
        'wordTimingReviewStatus': 'human-reviewed',
        'reviewerId': 'test-reviewer',
        'reviewedAtUtc': _reviewedAt,
      };
    }

    fixtures.add(<String, Object?>{
      'id': id,
      'mediaPath': mediaPath,
      'sha256': mediaSha,
      'durationMs': 12000,
      'language': language,
      'coverageTags': <String>[tag],
      'rights': <String, Object?>{
        'basis': 'written-permission',
        'licenseName': 'Test-only rights fixture',
        'reviewStatus': 'human-reviewed',
        'reviewerId': 'test-reviewer',
        'reviewedAtUtc': _reviewedAt,
        'attributionRequired': false,
        'evidencePath': rightsPath,
        'evidenceSha256': rightsSha,
      },
      'referenceTranscript': transcript,
      'editorialReference': <String, Object?>{
        'path': editorialPath,
        'sha256': editorialSha,
        'reviewStatus': 'human-reviewed',
        'reviewerId': 'test-reviewer',
        'reviewedAtUtc': _reviewedAt,
      },
    });
  }

  return <String, Object?>{
    'schema': phase10CorpusManifestSchema,
    'schemaVersion': phase10CorpusManifestSchemaVersion,
    'corpusId': 'cutawan-test-corpus',
    'corpusVersion': 'test-v1',
    'fixtures': fixtures,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('validates hashes and coverage without exposing private file paths',
      () async {
    final root = await Directory.systemTemp.createTemp('cutawan-phase10-');
    addTearDown(() => root.delete(recursive: true));
    final input = await _manifest(root);

    final report = await validatePhase10CorpusManifest(
      input,
      corpusRoot: root,
    );

    expect(report['readyForFieldEvaluation'], isTrue);
    expect(report['fixtureCount'], phase10RequiredCorpusCoverageTags.length);
    expect(report['verifiedMediaFileCount'], phase10RequiredCorpusCoverageTags.length);
    expect(report['verifiedRightsEvidenceFileCount'], phase10RequiredCorpusCoverageTags.length);
    expect(report['verifiedTranscriptFileCount'], phase10RequiredCorpusCoverageTags.length - 1);
    expect(report['verifiedEditorialReferenceFileCount'], phase10RequiredCorpusCoverageTags.length);
    expect((report['coverage'] as Map)['missingTags'], isEmpty);
    expect(report.toString(), isNot(contains(root.path)));
    expect(report.toString(), isNot(contains('test-media-')));
  });


  test('transcript verification is recorded per fixture, not inherited from prior files',
      () async {
    final root = await Directory.systemTemp.createTemp('cutawan-phase10-transcript-');
    addTearDown(() => root.delete(recursive: true));
    final input = await _manifest(root);
    final fixtures = input['fixtures'] as List;
    final second = fixtures[1] as Map;
    (second['referenceTranscript'] as Map)['sha256'] =
        List<String>.filled(64, '0').join();

    final report = await validatePhase10CorpusManifest(
      input,
      corpusRoot: root,
    );
    final results = report['fixtureResults'] as List;

    expect(results[0]['transcriptReferenceSha256Verified'], isTrue);
    expect(results[1]['transcriptReferenceSha256Verified'], isFalse);
    expect(report['validFixtureCount'], phase10RequiredCorpusCoverageTags.length - 1);
    expect(report['readyForFieldEvaluation'], isFalse);
  });

  test('hash mismatch prevents field-evaluation readiness', () async {
    final root = await Directory.systemTemp.createTemp('cutawan-phase10-hash-');
    addTearDown(() => root.delete(recursive: true));
    final input = await _manifest(root);
    final fixtures = input['fixtures'] as List;
    (fixtures.first as Map)['sha256'] = List<String>.filled(64, '0').join();

    final report = await validatePhase10CorpusManifest(
      input,
      corpusRoot: root,
    );

    expect(report['readyForFieldEvaluation'], isFalse);
    expect(
      (report['issues'] as List).any(
        (issue) => issue.toString().contains('media SHA-256 does not match'),
      ),
      isTrue,
    );
  });

  test('path traversal and missing files are rejected without reading outside root',
      () async {
    final root = await Directory.systemTemp.createTemp('cutawan-phase10-path-');
    addTearDown(() => root.delete(recursive: true));
    final input = await _manifest(root);
    final fixtures = input['fixtures'] as List;
    (fixtures.first as Map)['mediaPath'] = '../outside.bin';

    final report = await validatePhase10CorpusManifest(
      input,
      corpusRoot: root,
    );

    expect(report['readyForFieldEvaluation'], isFalse);
    expect(
      (report['issues'] as List).any(
        (issue) => issue.toString().contains('safe relative path'),
      ),
      isTrue,
    );
    expect(report.toString(), isNot(contains(root.parent.path)));
  });

  test('missing required corpus coverage remains incomplete', () async {
    final root = await Directory.systemTemp.createTemp('cutawan-phase10-coverage-');
    addTearDown(() => root.delete(recursive: true));
    final input = await _manifest(root);
    final fixtures = input['fixtures'] as List;
    (fixtures.first as Map)['coverageTags'] = <String>[];

    final report = await validatePhase10CorpusManifest(
      input,
      corpusRoot: root,
    );

    expect(report['readyForFieldEvaluation'], isFalse);
    expect((report['coverage'] as Map)['missingTags'], isNotEmpty);
  });

  test('unreviewed transcript and rights records are not accepted', () async {
    final root = await Directory.systemTemp.createTemp('cutawan-phase10-review-');
    addTearDown(() => root.delete(recursive: true));
    final input = await _manifest(root);
    final fixtures = input['fixtures'] as List;
    final fixtureWithInvalidRights = fixtures.first as Map;
    final fixtureWithInvalidTiming = fixtures[1] as Map;
    (fixtureWithInvalidRights['rights'] as Map)['reviewStatus'] = 'pending';
    (fixtureWithInvalidTiming['referenceTranscript'] as Map)['wordTimingReviewStatus'] = 'pending';

    final report = await validatePhase10CorpusManifest(
      input,
      corpusRoot: root,
    );

    expect(report['readyForFieldEvaluation'], isFalse);
    expect(
      (report['issues'] as List).any(
        (issue) => issue.toString().contains('rights review must be human-reviewed'),
      ),
      isTrue,
    );
    expect(
      (report['issues'] as List).any(
        (issue) => issue.toString().contains('word timings must be human-reviewed'),
      ),
      isTrue,
    );
  });

  test('no-audio entries cannot carry fabricated transcript references', () async {
    final root = await Directory.systemTemp.createTemp('cutawan-phase10-no-audio-');
    addTearDown(() => root.delete(recursive: true));
    final input = await _manifest(root);
    final fixtures = input['fixtures'] as List;
    final noAudio = fixtures.last as Map;
    noAudio['referenceTranscript'] = <String, Object?>{};

    final report = await validatePhase10CorpusManifest(
      input,
      corpusRoot: root,
    );

    expect(report['readyForFieldEvaluation'], isFalse);
    expect(
      (report['issues'] as List).any(
        (issue) => issue.toString().contains('no-audio fixture must not claim a transcript'),
      ),
      isTrue,
    );
  });
}
