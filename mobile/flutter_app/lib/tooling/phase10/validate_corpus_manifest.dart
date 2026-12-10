import 'dart:convert';
import 'dart:io';

import 'corpus_manifest.dart';

Future<void> main(List<String> args) async {
  if (args.contains('--help')) {
    stdout.writeln(
      'Usage: dart run lib/tooling/phase10/validate_corpus_manifest.dart '
      '--input <manifest.json> --corpus-root <private-corpus-directory> '
      '[--output <validation-report.json>]',
    );
    return;
  }

  try {
    final inputPath = _option(args, '--input');
    final rootPath = _option(args, '--corpus-root');
    if (inputPath == null || rootPath == null) {
      throw const FormatException(
        'Both --input and --corpus-root are required.',
      );
    }

    final decoded = jsonDecode(await File(inputPath).readAsString());
    if (decoded is! Map) {
      throw const FormatException('Manifest input must be a JSON object.');
    }
    final manifest = <String, Object?>{};
    for (final entry in decoded.entries) {
      if (entry.key is! String) {
        throw const FormatException('Manifest keys must be strings.');
      }
      manifest[entry.key as String] = entry.value;
    }

    final report = await validatePhase10CorpusManifest(
      manifest,
      corpusRoot: Directory(rootPath),
    );
    final encoded = const JsonEncoder.withIndent('  ').convert(report);
    final outputPath = _option(args, '--output');
    if (outputPath == null) {
      stdout.writeln(encoded);
    } else {
      await File(outputPath).writeAsString('$encoded\n');
      stdout.writeln('Wrote Phase 10 corpus validation report.');
    }

    if (report['readyForFieldEvaluation'] != true) {
      exitCode = 2;
    }
  } on Object catch (error) {
    stderr.writeln('Phase 10 corpus validation failed: $error');
    exitCode = 65;
  }
}

String? _option(List<String> args, String name) {
  final index = args.indexOf(name);
  if (index < 0) {
    return null;
  }
  if (index + 1 >= args.length || args[index + 1].startsWith('--')) {
    throw FormatException(name + ' requires a value');
  }
  return args[index + 1];
}
