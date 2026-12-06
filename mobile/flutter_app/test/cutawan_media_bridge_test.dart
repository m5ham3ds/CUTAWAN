import 'package:cutawan_media_bridge/cutawan_media_bridge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.cutawan.mobile/media_background');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'verifyHeadlessRegistration') {
        return <String, Object?>{'registered': true};
      }
      if (call.method == 'extractAudio') {
        return <String, Object?>{
          'path': '/cache/audio.wav',
          'sampleRate': 16000,
          'channels': 1,
          'pcmBytes': 32000,
          'visualSamples': <Object>[],
        };
      }
      return <String, Object?>{
        'sha256': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
        'sourceDurationMs': 1000,
        'samples': <Object>[],
      };
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('headless registration probe invokes the native plugin channel', () async {
    final result = await CutawanMediaBridge.verifyRegistration();

    expect(result['registered'], isTrue);
    expect(calls.single.method, 'verifyHeadlessRegistration');
  });

  test('media operations use the isolated background channel', () async {
    await CutawanMediaBridge.inspectVideo('content://media/external/video/media/1');
    await CutawanMediaBridge.fingerprintVideo('content://media/external/video/media/1');
    await CutawanMediaBridge.analyzeFaces('content://media/external/video/media/1');
    await CutawanMediaBridge.extractAudio('content://media/external/video/media/1');

    expect(
      calls.map((call) => call.method).toList(),
      ['inspectVideo', 'fingerprintVideo', 'analyzeFaces', 'extractAudio'],
    );
  });
}
