import 'dart:io';

import 'package:cutawan_mobile/services/android_audio_extractor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.cutawan.mobile/media_background');

  late Directory temporaryDirectory;
  late File wavFile;
  late List<Object?> visualSamples;

  setUp(() async {
    temporaryDirectory =
        await Directory.systemTemp.createTemp('cutawan-audio-extractor-test-');
    wavFile = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}extracted.wav',
    );
    final header = List<int>.filled(44, 0);
    header.setRange(0, 4, 'RIFF'.codeUnits);
    header.setRange(8, 12, 'WAVE'.codeUnits);
    await wavFile.writeAsBytes(header, flush: true);

    visualSamples = <Object?>[
      <Object?, Object?>{
        'timestampMs': 125,
        'changeScore': 0.75,
      },
    ];

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'extractAudio');
      return <String, Object?>{
        'path': wavFile.path,
        'sampleRate': 16000,
        'channels': 1,
        'pcmBytes': 32000,
        'visualSamples': visualSamples,
      };
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('normalizes platform maps with dynamic key types', () async {
    final result = await AndroidAudioExtractor().extract('file:///source.mp4');

    expect(result.wavFile.path, wavFile.path);
    expect(result.visualSamples, hasLength(1));
    expect(result.visualSamples.single.timestampMs, 125);
    expect(result.visualSamples.single.changeScore, 0.75);
  });

  test('rejects visual samples that have non-string map keys', () async {
    visualSamples = <Object?>[
      <Object?, Object?>{42: 'invalid-key'},
    ];

    await expectLater(
      AndroidAudioExtractor().extract('file:///source.mp4'),
      throwsA(isA<FormatException>()),
    );
  });
}
