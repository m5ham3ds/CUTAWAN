import 'package:cutawan_mobile/services/android_video_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.cutawan.mobile/media');
  const backgroundChannel = MethodChannel('com.cutawan.mobile/media_background');
  final calls = <MethodCall>[];
  final backgroundCalls = <MethodCall>[];

  Map<String, Object?> payload() => {
        'uri': 'content://media/external/video/media/42',
        'displayName': 'sample.mp4',
        'mimeType': 'video/mp4',
        'sizeBytes': 1200000,
        'durationMs': 60000,
        'width': 1280,
        'height': 720,
        'rotationDegrees': 0,
        'importedAtUtc': '2026-11-20T01:00:00.000Z',
      };

  setUp(() {
    calls.clear();
    backgroundCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'pickVideo') return payload();
      return null;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(backgroundChannel, (call) async {
      backgroundCalls.add(call);
      if (call.method == 'inspectVideo') return payload();
      if (call.method == 'fingerprintVideo') {
        return <String, Object?>{
          'sha256': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
        };
      }
      if (call.method == 'getAvailableStorageBytes') return 987654321;
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(backgroundChannel, null);
  });

  test('pickVideo decodes Android metadata into the project media contract',
      () async {
    final metadata = await AndroidVideoPicker.pickVideo();

    expect(metadata, isNotNull);
    expect(metadata!.displayName, 'sample.mp4');
    expect(metadata.durationMs, 60000);
    expect(calls.single.method, 'pickVideo');
  });

  test('inspectVideo sends the persisted content URI back to Android', () async {
    final metadata = await AndroidVideoPicker.inspectVideo(
      'content://media/external/video/media/42',
    );

    expect(metadata.uri, 'content://media/external/video/media/42');
    expect(backgroundCalls.single.method, 'inspectVideo');
    expect(backgroundCalls.single.arguments, {
      'uri': 'content://media/external/video/media/42',
    });
  });

  test('releasing a persisted SAF grant is sent to Android', () async {
    await AndroidVideoPicker.releasePersistedPermission(
      'content://media/external/video/media/42',
    );

    expect(calls.single.method, 'releasePersistedPermission');
    expect(calls.single.arguments, {
      'uri': 'content://media/external/video/media/42',
    });
  });

  test('fingerprintVideo uses the background-capable media bridge', () async {
    final fingerprint = await AndroidVideoPicker.fingerprintVideo(
      'content://media/external/video/media/42',
    );

    expect(
      fingerprint,
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
    );
    expect(backgroundCalls.single.method, 'fingerprintVideo');
    expect(backgroundCalls.single.arguments, {
      'uri': 'content://media/external/video/media/42',
    });
  });

  test('available storage is queried through the headless-capable media bridge', () async {
    expect(await AndroidVideoPicker.availableStorageBytes(), 987654321);
    expect(backgroundCalls.single.method, 'getAvailableStorageBytes');
  });

  test('cancelled selection returns null', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => null);

    expect(await AndroidVideoPicker.pickVideo(), isNull);
  });
}
