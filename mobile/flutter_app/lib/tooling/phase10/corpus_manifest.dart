import 'dart:io';

import 'package:crypto/crypto.dart';

const String phase10CorpusManifestSchema =
    'org.cutawan.phase10.corpus-manifest';
const int phase10CorpusManifestSchemaVersion = 1;

const List<String> phase10RequiredCorpusCoverageTags = <String>[
  'arabic-single-speaker-interview',
  'arabic-overlapping-multi-speaker',
  'english-interview-podcast',
  'gaming-webcam',
  'screen-demonstration',
  'speech-light-music-heavy',
  'portrait',
  'landscape',
  'rotated-device-footage',
  'short-media',
  'long-media',
  'partial-corrupt-video',
  'no-audio-source',
];

const Set<String> _allowedRightsBases = <String>{
  'public-domain',
  'creative-commons',
  'written-permission',
  'owned-by-contributor',
  'other-documented',
};

class _VerifiedFile {
  const _VerifiedFile(this.bytes);

  final int bytes;
}

/// Checks a private, local corpus manifest and its referenced files.
///
/// Only hashes, IDs and aggregate counts are returned. Absolute paths, file
/// names, media content, transcripts and rights-document content are never
/// copied into the report. This validates metadata and file identity; it does
/// not decode media or make a legal determination about the rights evidence.
Future<Map<String, Object?>> validatePhase10CorpusManifest(
  Map<String, Object?> input, {
  required Directory corpusRoot,
}) async {
  _expect(
    input['schema'] == phase10CorpusManifestSchema,
    'schema must be ' + phase10CorpusManifestSchema,
  );
  _expect(
    input['schemaVersion'] == phase10CorpusManifestSchemaVersion,
    'unsupported schemaVersion',
  );

  final corpusId = _requiredId(input['corpusId'], 'corpusId');
  final corpusVersion = _requiredString(input['corpusVersion'], 'corpusVersion');

  String rootPath;
  try {
    rootPath = await corpusRoot.resolveSymbolicLinks();
  } on FileSystemException {
    throw const FormatException('corpusRoot must be an existing directory');
  }
  final rootType = await FileSystemEntity.type(rootPath, followLinks: false);
  _expect(rootType == FileSystemEntityType.directory,
      'corpusRoot must resolve to a directory');

  final rawFixtures = _asList(input['fixtures'], 'fixtures');
  final issues = <String>[];
  final fixtureIds = <String>{};
  final mediaPaths = <String>{};
  final mediaHashes = <String>{};
  final coveredTags = <String>{};
  final fixtureResults = <Map<String, Object?>>[];

  var verifiedMediaFiles = 0;
  var verifiedRightsEvidenceFiles = 0;
  var verifiedTranscriptFiles = 0;
  var verifiedEditorialReferenceFiles = 0;
  var totalVerifiedBytes = 0;

  for (var index = 0; index < rawFixtures.length; index++) {
    final prefix = 'fixture[' + index.toString() + ']';
    try {
      final fixture = _asMap(rawFixtures[index], prefix);
      final fixtureId = _requiredId(fixture['id'], prefix + '.id');
      if (!fixtureIds.add(fixtureId)) {
        issues.add('fixture ' + fixtureId + ': duplicate fixture id');
        continue;
      }

      final language = _requiredString(
        fixture['language'],
        'fixture ' + fixtureId + '.language',
      );
      _expect(
        const <String>{'ar', 'en', 'none'}.contains(language),
        'fixture ' + fixtureId + ': language must be ar, en or none',
      );
      final durationMs = _requiredInt(
        fixture['durationMs'],
        'fixture ' + fixtureId + '.durationMs',
      );
      _expect(durationMs > 0,
          'fixture ' + fixtureId + ': durationMs must be positive');

      final tags = _asList(
        fixture['coverageTags'],
        'fixture ' + fixtureId + '.coverageTags',
      );
      _expect(tags.isNotEmpty,
          'fixture ' + fixtureId + ': coverageTags must not be empty');
      final fixtureTags = <String>{};
      for (final rawTag in tags) {
        _expect(rawTag is String,
            'fixture ' + fixtureId + ': coverage tags must be strings');
        final tag = (rawTag as String).trim();
        _expect(
          phase10RequiredCorpusCoverageTags.contains(tag),
          'fixture ' + fixtureId + ': unknown coverage tag ' + tag,
        );
        _expect(
          fixtureTags.add(tag),
          'fixture ' + fixtureId + ': duplicate coverage tag ' + tag,
        );
      }
      if (fixtureTags.contains('arabic-single-speaker-interview') ||
          fixtureTags.contains('arabic-overlapping-multi-speaker')) {
        _expect(language == 'ar',
            'fixture ' + fixtureId + ': Arabic coverage requires language ar');
      }
      if (fixtureTags.contains('english-interview-podcast')) {
        _expect(language == 'en',
            'fixture ' + fixtureId + ': English coverage requires language en');
      }
      if (fixtureTags.contains('no-audio-source')) {
        _expect(language == 'none',
            'fixture ' + fixtureId + ': no-audio-source requires language none');
      }
      if (language == 'none') {
        _expect(
          fixtureTags.contains('no-audio-source'),
          'fixture ' + fixtureId + ': language none requires no-audio-source tag',
        );
      }
      coveredTags.addAll(fixtureTags);

      final mediaPath = _requiredString(
        fixture['mediaPath'],
        'fixture ' + fixtureId + '.mediaPath',
      );
      _expect(
        mediaPaths.add(mediaPath),
        'fixture ' + fixtureId + ': mediaPath is reused by another fixture',
      );
      final mediaSha = _requiredSha256(
        fixture['sha256'],
        'fixture ' + fixtureId + '.sha256',
      );
      _expect(
        mediaHashes.add(mediaSha),
        'fixture ' + fixtureId + ': media SHA-256 is duplicated',
      );
      final media = await _verifyReferencedFile(
        rootPath: rootPath,
        fixtureId: fixtureId,
        label: 'media',
        relativePath: mediaPath,
        expectedSha256: mediaSha,
        issues: issues,
      );
      if (media != null) {
        verifiedMediaFiles++;
        totalVerifiedBytes += media.bytes;
      }

      final rights = _asMap(
        fixture['rights'],
        'fixture ' + fixtureId + '.rights',
      );
      final rightsBasis = _requiredString(
        rights['basis'],
        'fixture ' + fixtureId + '.rights.basis',
      );
      _expect(
        _allowedRightsBases.contains(rightsBasis),
        'fixture ' + fixtureId + ': unsupported rights basis',
      );
      _requiredString(
        rights['licenseName'],
        'fixture ' + fixtureId + '.rights.licenseName',
      );
      _expect(
        rights['reviewStatus'] == 'human-reviewed',
        'fixture ' + fixtureId + ': rights review must be human-reviewed',
      );
      _requiredReviewer(
        rights['reviewerId'],
        'fixture ' + fixtureId + '.rights.reviewerId',
      );
      _requiredUtc(
        rights['reviewedAtUtc'],
        'fixture ' + fixtureId + '.rights.reviewedAtUtc',
      );
      final attributionRequired = rights['attributionRequired'];
      _expect(
        attributionRequired is bool,
        'fixture ' + fixtureId + ': rights.attributionRequired must be boolean',
      );
      if (attributionRequired == true) {
        _requiredString(
          rights['attributionText'],
          'fixture ' + fixtureId + '.rights.attributionText',
        );
      }
      final rightsPath = _requiredString(
        rights['evidencePath'],
        'fixture ' + fixtureId + '.rights.evidencePath',
      );
      final rightsSha = _requiredSha256(
        rights['evidenceSha256'],
        'fixture ' + fixtureId + '.rights.evidenceSha256',
      );
      final rightsFile = await _verifyReferencedFile(
        rootPath: rootPath,
        fixtureId: fixtureId,
        label: 'rights evidence',
        relativePath: rightsPath,
        expectedSha256: rightsSha,
        issues: issues,
      );
      if (rightsFile != null) {
        verifiedRightsEvidenceFiles++;
        totalVerifiedBytes += rightsFile.bytes;
      }

      final rawTranscript = fixture['referenceTranscript'];
      if (language == 'none') {
        _expect(
          rawTranscript == null,
          'fixture ' + fixtureId + ': no-audio fixture must not claim a transcript',
        );
      } else {
        final transcript = _asMap(
          rawTranscript,
          'fixture ' + fixtureId + '.referenceTranscript',
        );
        _expect(
          transcript['reviewStatus'] == 'human-reviewed',
          'fixture ' + fixtureId + ': transcript must be human-reviewed',
        );
        _expect(
          transcript['wordTimingReviewStatus'] == 'human-reviewed',
          'fixture ' + fixtureId + ': word timings must be human-reviewed',
        );
        _expect(
          transcript['language'] == language,
          'fixture ' + fixtureId + ': transcript language must match fixture',
        );
        _requiredReviewer(
          transcript['reviewerId'],
          'fixture ' + fixtureId + '.referenceTranscript.reviewerId',
        );
        _requiredUtc(
          transcript['reviewedAtUtc'],
          'fixture ' + fixtureId + '.referenceTranscript.reviewedAtUtc',
        );
        final transcriptPath = _requiredString(
          transcript['path'],
          'fixture ' + fixtureId + '.referenceTranscript.path',
        );
        final transcriptSha = _requiredSha256(
          transcript['sha256'],
          'fixture ' + fixtureId + '.referenceTranscript.sha256',
        );
        final transcriptFile = await _verifyReferencedFile(
          rootPath: rootPath,
          fixtureId: fixtureId,
          label: 'transcript reference',
          relativePath: transcriptPath,
          expectedSha256: transcriptSha,
          issues: issues,
        );
        if (transcriptFile != null) {
          verifiedTranscriptFiles++;
          totalVerifiedBytes += transcriptFile.bytes;
        }
      }

      final editorial = _asMap(
        fixture['editorialReference'],
        'fixture ' + fixtureId + '.editorialReference',
      );
      _expect(
        editorial['reviewStatus'] == 'human-reviewed',
        'fixture ' + fixtureId + ': editorial moments must be human-reviewed',
      );
      _requiredReviewer(
        editorial['reviewerId'],
        'fixture ' + fixtureId + '.editorialReference.reviewerId',
      );
      _requiredUtc(
        editorial['reviewedAtUtc'],
        'fixture ' + fixtureId + '.editorialReference.reviewedAtUtc',
      );
      final editorialPath = _requiredString(
        editorial['path'],
        'fixture ' + fixtureId + '.editorialReference.path',
      );
      final editorialSha = _requiredSha256(
        editorial['sha256'],
        'fixture ' + fixtureId + '.editorialReference.sha256',
      );
      final editorialFile = await _verifyReferencedFile(
        rootPath: rootPath,
        fixtureId: fixtureId,
        label: 'editorial reference',
        relativePath: editorialPath,
        expectedSha256: editorialSha,
        issues: issues,
      );
      if (editorialFile != null) {
        verifiedEditorialReferenceFiles++;
        totalVerifiedBytes += editorialFile.bytes;
      }

      fixtureResults.add(<String, Object?>{
        'id': fixtureId,
        'language': language,
        'durationMs': durationMs,
        'coverageTags': fixtureTags.toList()..sort(),
        'mediaSha256Verified': media != null,
        'rightsEvidenceSha256Verified': rightsFile != null,
        'transcriptReferenceSha256Verified':
            language == 'none' ? null : verifiedTranscriptFiles > 0,
        'editorialReferenceSha256Verified': editorialFile != null,
      });
    } on FormatException catch (error) {
      issues.add(prefix + ': ' + error.message);
    }
  }

  final missingTags = phase10RequiredCorpusCoverageTags
      .where((tag) => !coveredTags.contains(tag))
      .toList(growable: false);
  if (rawFixtures.isEmpty) {
    issues.add('fixtures must contain at least one corpus entry');
  }

  final ready = issues.isEmpty && missingTags.isEmpty;
  return <String, Object?>{
    'schema': phase10CorpusManifestSchema,
    'schemaVersion': phase10CorpusManifestSchemaVersion,
    'validatedAtUtc': DateTime.now().toUtc().toIso8601String(),
    'corpusId': corpusId,
    'corpusVersion': corpusVersion,
    'fixtureCount': rawFixtures.length,
    'validFixtureCount': fixtureResults.length,
    'verifiedMediaFileCount': verifiedMediaFiles,
    'verifiedRightsEvidenceFileCount': verifiedRightsEvidenceFiles,
    'verifiedTranscriptFileCount': verifiedTranscriptFiles,
    'verifiedEditorialReferenceFileCount': verifiedEditorialReferenceFiles,
    'totalVerifiedFileBytes': totalVerifiedBytes,
    'coverage': <String, Object?>{
      'requiredTags': phase10RequiredCorpusCoverageTags,
      'coveredTags': coveredTags.toList()..sort(),
      'missingTags': missingTags,
    },
    'fixtureResults': fixtureResults,
    'issues': issues,
    'readyForFieldEvaluation': ready,
  };
}

Future<_VerifiedFile?> _verifyReferencedFile({
  required String rootPath,
  required String fixtureId,
  required String label,
  required String relativePath,
  required String expectedSha256,
  required List<String> issues,
}) async {
  final safePath = _safeRelativePath(relativePath);
  if (safePath == null) {
    issues.add('fixture ' + fixtureId + ': ' + label +
        ' path must be a safe relative path');
    return null;
  }

  try {
    final candidatePath = rootPath +
        Platform.pathSeparator +
        safePath.split('/').join(Platform.pathSeparator);
    final resolvedPath = await File(candidatePath).resolveSymbolicLinks();
    final rootPrefix = rootPath.endsWith(Platform.pathSeparator)
        ? rootPath
        : rootPath + Platform.pathSeparator;
    if (!resolvedPath.startsWith(rootPrefix)) {
      issues.add('fixture ' + fixtureId + ': ' + label +
          ' path resolves outside corpusRoot');
      return null;
    }
    final type = await FileSystemEntity.type(
      resolvedPath,
      followLinks: false,
    );
    if (type != FileSystemEntityType.file) {
      issues.add('fixture ' + fixtureId + ': ' + label +
          ' reference is not a regular file');
      return null;
    }
    final file = File(resolvedPath);
    final digest = await sha256.bind(file.openRead()).first;
    if (digest.toString().toLowerCase() != expectedSha256.toLowerCase()) {
      issues.add('fixture ' + fixtureId + ': ' + label +
          ' SHA-256 does not match the manifest');
      return null;
    }
    return _VerifiedFile(await file.length());
  } on FileSystemException {
    issues.add('fixture ' + fixtureId + ': ' + label +
        ' file is missing or cannot be read');
    return null;
  }
}

String? _safeRelativePath(String value) {
  if (value.isEmpty ||
      value.startsWith('/') ||
      value.startsWith(r'\') ||
      value.contains(r'\') ||
      value.contains(':')) {
    return null;
  }
  final segments = value.split('/');
  if (segments.any((segment) =>
      segment.isEmpty || segment == '.' || segment == '..')) {
    return null;
  }
  return value;
}

Map<String, Object?> _asMap(Object? value, String field) {
  if (value is! Map) {
    throw FormatException(field + ' must be a JSON object');
  }
  final result = <String, Object?>{};
  for (final entry in value.entries) {
    if (entry.key is! String) {
      throw FormatException(field + ' keys must be strings');
    }
    result[entry.key as String] = entry.value;
  }
  return result;
}

List<Object?> _asList(Object? value, String field) {
  if (value is! List) {
    throw FormatException(field + ' must be a JSON array');
  }
  return value.cast<Object?>();
}

String _requiredString(Object? value, String field) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException(field + ' must be a non-empty string');
  }
  return value.trim();
}

String _requiredId(Object? value, String field) {
  final result = _requiredString(value, field);
  if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$').hasMatch(result)) {
    throw FormatException(field + ' must be a 1–64 character safe ID');
  }
  return result;
}

String _requiredReviewer(Object? value, String field) =>
    _requiredId(value, field);

String _requiredSha256(Object? value, String field) {
  final result = _requiredString(value, field).toLowerCase();
  if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(result)) {
    throw FormatException(field + ' must be a 64-character SHA-256');
  }
  return result;
}

int _requiredInt(Object? value, String field) {
  if (value is! int) {
    throw FormatException(field + ' must be an integer');
  }
  return value;
}

DateTime _requiredUtc(Object? value, String field) {
  final text = _requiredString(value, field);
  final parsed = DateTime.tryParse(text);
  if (parsed == null || !parsed.isUtc) {
    throw FormatException(field + ' must be a UTC ISO-8601 timestamp');
  }
  return parsed;
}

void _expect(bool condition, String message) {
  if (!condition) {
    throw FormatException(message);
  }
}
