import 'package:cutawan_mobile/services/model_download_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('com.cutawan.mobile/media');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <MethodCall>[];
  var statusResponse = <String, Object?>{
    'modelId': 'qwen2.5-0.5b-instruct-q4_k_m',
    'workId': 'a2c3c50a-f9f2-470d-89e9-2820a9a6f42b',
    'state': 'running',
    'progress': 37,
    'receivedBytes': 181818012,
    'totalBytes': 491400032,
  };

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'startModelDownload':
          return {'workId': 'a2c3c50a-f9f2-470d-89e9-2820a9a6f42b'};
        case 'getModelDownloadStatus':
          return statusResponse;
        case 'cancelModelDownload':
          return true;
        default:
          throw MissingPluginException('Unexpected method: ${call.method}');
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  test('queues a pinned model manifest through Android WorkManager', () async {
    final workId = await ModelDownloadService.start(
      modelId: 'qwen2.5-0.5b-instruct-q4_k_m',
      displayName: 'Qwen2.5 0.5B',
      url: 'https://huggingface.co/Qwen/model/resolve/revision/model.gguf',
      targetPath: '/data/user/0/app/files/cutawan_models/model.gguf',
      expectedBytes: 491400032,
      expectedSha256:
          '74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db',
    );

    expect(workId, 'a2c3c50a-f9f2-470d-89e9-2820a9a6f42b');
    expect(calls.single.method, 'startModelDownload');
    expect(calls.single.arguments, {
      'modelId': 'qwen2.5-0.5b-instruct-q4_k_m',
      'displayName': 'Qwen2.5 0.5B',
      'url': 'https://huggingface.co/Qwen/model/resolve/revision/model.gguf',
      'targetPath': '/data/user/0/app/files/cutawan_models/model.gguf',
      'expectedBytes': 491400032,
      'expectedSha256':
          '74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db',
    });
  });

  test('rejects public HTTP or non-Hugging-Face download URLs', () async {
    Future<void> startWith(String url) => ModelDownloadService.start(
          modelId: 'whisper-base',
          displayName: 'Whisper Base',
          url: url,
          targetPath: '/data/user/0/app/files/ggml-base.bin',
          expectedBytes: 147951465,
          expectedSha256:
              '60ed5bc3dd14eea856493d334349b405782ddcaf0028d4b5df4088345fba2efe',
        );

    await expectLater(
      startWith('http://huggingface.co/model.bin'),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      startWith('https://example.com/model.bin'),
      throwsA(isA<FormatException>()),
    );
    expect(calls, isEmpty);
  });

  test('restores the durable download state and byte progress', () async {
    final snapshot = await ModelDownloadService.status(
      'qwen2.5-0.5b-instruct-q4_k_m',
    );

    expect(snapshot.state, ModelDownloadState.running);
    expect(snapshot.isActive, isTrue);
    expect(snapshot.progress, 0.37);
    expect(snapshot.receivedBytes, 181818012);
    expect(snapshot.totalBytes, 491400032);
    expect(calls.single.method, 'getModelDownloadStatus');
  });

  test('reports success after the checksum-verified worker completes', () async {
    statusResponse = {
      'modelId': 'qwen2.5-0.5b-instruct-q4_k_m',
      'workId': 'a2c3c50a-f9f2-470d-89e9-2820a9a6f42b',
      'state': 'succeeded',
      'progress': 100,
      'receivedBytes': 491400032,
      'totalBytes': 491400032,
    };

    final snapshot = await ModelDownloadService.status(
      'qwen2.5-0.5b-instruct-q4_k_m',
    );

    expect(snapshot.state, ModelDownloadState.succeeded);
    expect(snapshot.isActive, isFalse);
    expect(snapshot.progress, 1);
  });

  test('cancels the WorkManager job by managed model ID', () async {
    await ModelDownloadService.cancel('whisper-base');

    expect(calls.single.method, 'cancelModelDownload');
    expect(calls.single.arguments, {'modelId': 'whisper-base'});
  });
}
