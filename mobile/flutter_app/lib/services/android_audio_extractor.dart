import 'dart:io';

import 'package:cutawan_media_bridge/cutawan_media_bridge.dart';
import 'package:flutter/services.dart';

import '../domain/transcript_contract.dart';

class AudioExtractionResult {
  const AudioExtractionResult({
    required this.wavFile,
    required this.visualSamples,
  });

  final File wavFile;
  final List<VisualSceneSample> visualSamples;
}

class AndroidAudioExtractor {
  Future<AudioExtractionResult> extract(String sourceUri) async {
    final result = await CutawanMediaBridge.extractAudio(sourceUri);
    if (result['path'] is! String) {
      throw const FormatException('Android did not return an extracted audio file.');
    }
    final file = File(result['path'] as String);
    if (!await file.exists() || await file.length() < 44) {
      throw const FileSystemException('Extracted WAV file is missing or empty.');
    }
    final handle = await file.open(mode: FileMode.read);
    final header = await handle.read(12);
    await handle.close();
    if (header.length != 12 ||
        String.fromCharCodes(header.take(4)) != 'RIFF' ||
        String.fromCharCodes(header.skip(8).take(4)) != 'WAVE') {
      throw const FormatException('Android returned an invalid WAV container.');
    }
    final rawSamples = result['visualSamples'];
    final visual = rawSamples is List
        ? rawSamples
            .map((item) {
              // StandardMessageCodec decodes nested platform maps as
              // Map<Object?, Object?> on some Flutter/Android combinations.
              // Normalize the map before passing it to the typed JSON model.
              if (item is! Map) {
                throw const FormatException('Visual sample must be a JSON object.');
              }
              final normalized = <String, dynamic>{};
              for (final entry in item.entries) {
                final key = entry.key;
                if (key is! String) {
                  throw const FormatException('Visual sample keys must be strings.');
                }
                normalized[key] = entry.value;
              }
              return VisualSceneSample.fromJson(normalized);
            })
            .toList(growable: false)
        : const <VisualSceneSample>[];
    return AudioExtractionResult(wavFile: file, visualSamples: visual);
  }
}
