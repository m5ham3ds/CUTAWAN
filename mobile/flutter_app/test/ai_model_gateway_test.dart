import 'dart:convert';

import 'package:cutawan_mobile/services/ai_model_gateway.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MemorySecretStorage implements AiSecretStorage {
  final values = <String, String>{};

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  test('safe model-list GET retries a rate limit once and honors Retry-After', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.openAi, 'test-openai-key');
    await credentials.saveCloudConsent(true);
    var requests = 0;
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests++;
        if (requests == 1) {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'rate_limit_exceeded',
                'message': 'sensitive response body must not be surfaced',
              },
            }),
            429,
            headers: {'retry-after': '0'},
          );
        }
        return http.Response(jsonEncode({
          'data': [{'id': 'gpt-test'}],
        }), 200);
      }),
    );

    final models = await gateway.listModels(AiProviderId.openAi);
    expect(models.single.id, 'gpt-test');
    expect(requests, 2);
    gateway.close();
  });

  test('safe model-list GET stops after bounded retries and classifies provider errors', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.openAi, 'test-openai-key');
    await credentials.saveCloudConsent(true);
    var requests = 0;
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests++;
        return http.Response(jsonEncode({
          'error': {
            'code': 'server_busy',
            'message': 'private prompt echo must never be exposed',
          },
        }), 503);
      }),
    );

    AiProviderRequestException? failure;
    try {
      await gateway.listModels(AiProviderId.openAi);
    } on AiProviderRequestException catch (error) {
      failure = error;
    }
    expect(requests, 3);
    expect(failure, isNotNull);
    expect(failure!.failureKind, AiProviderFailureKind.serviceUnavailable);
    expect(failure.provider, AiProviderId.openAi);
    expect(failure.toString(), isNot(contains('private prompt echo')));
    gateway.close();
  });

  test('Gemini quota responses use provider status and do not expose response text', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.gemini, 'test-gemini-key');
    await credentials.saveCloudConsent(true);
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async => http.Response(jsonEncode({
        'error': {
          'code': 429,
          'status': 'RESOURCE_EXHAUSTED',
          'message': 'private provider details',
        },
      }), 429, headers: {'retry-after': '0'})),
    );

    AiProviderRequestException? failure;
    try {
      await gateway.listModels(AiProviderId.gemini);
    } on AiProviderRequestException catch (error) {
      failure = error;
    }
    expect(failure, isNotNull);
    expect(failure!.code, 'RESOURCE_EXHAUSTED');
    expect(failure.failureKind, AiProviderFailureKind.quotaExceeded);
    expect(failure.userMessage, contains('الحصة'));
    expect(failure.toString(), isNot(contains('private provider details')));
    gateway.close();
  });

  test('completion POST is never automatically retried after a rate limit', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.openAi, 'test-openai-key');
    await credentials.saveCloudConsent(true);
    var requests = 0;
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests++;
        return http.Response(jsonEncode({
          'error': {'code': 'rate_limit_exceeded'},
        }), 429, headers: {'retry-after': '0'});
      }),
    );

    AiProviderRequestException? failure;
    try {
      await gateway.complete(
        AiProviderId.openAi,
        modelId: 'gpt-test',
        prompt: 'test only',
      );
    } on AiProviderRequestException catch (error) {
      failure = error;
    }
    expect(requests, 1);
    expect(failure, isNotNull);
    expect(failure!.failureKind, AiProviderFailureKind.rateLimited);
    expect(failure.isRetryable, isTrue);
    gateway.close();
  });

  test('provider catalog includes local/cloud-compatible choices', () {
    expect(AiProviderCatalog.providers.map((p) => p.id), containsAll([
      AiProviderId.openAi,
      AiProviderId.gemini,
      AiProviderId.huggingFace,
      AiProviderId.compatible,
    ]));
    expect(
      AiProviderCatalog.byId(AiProviderId.compatible).keyRequired,
      isFalse,
    );
  });

  test('API key is kept in the secure-storage adapter and can be removed', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    await credentials.saveApiKey(AiProviderId.openAi, 'test-secret-key');
    expect(await credentials.hasApiKey(AiProviderId.openAi), isTrue);
    expect(await credentials.readApiKey(AiProviderId.openAi), 'test-secret-key');
    expect(storage.values.values, contains('test-secret-key'));
    await credentials.deleteApiKey(AiProviderId.openAi);
    expect(await credentials.hasApiKey(AiProviderId.openAi), isFalse);
  });

  test('removing provider credentials never removes the saved model choice', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    await credentials.saveApiKey(AiProviderId.openAi, 'temporary-secret');
    await credentials.saveSelectedModel(AiProviderId.openAi, 'gpt-saved-model');
    await credentials.deleteApiKey(AiProviderId.openAi);
    expect(await credentials.hasApiKey(AiProviderId.openAi), isFalse);
    expect(
      await credentials.readSelectedModel(AiProviderId.openAi),
      'gpt-saved-model',
    );
  });

  test('public model catalog works without API keys and classifies output modality', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      expect(request.url.host, 'models.dev');
      expect(request.url.path, '/api.json');
      return http.Response(jsonEncode({
        'openai': {
          'models': {
            'gpt-public': {
              'name': 'Public text model',
              'modalities': {'input': ['text'], 'output': ['text']},
              'limit': {'context': 128000},
            },
            'image-public': {
              'name': 'Public image generator',
              'modalities': {'input': ['text'], 'output': ['image']},
            },
            'video-public': {
              'name': 'Public video generator',
              'modalities': {'input': ['text', 'image'], 'output': ['video']},
            },
          },
        },
      }), 200);
    });
    final gateway = AiModelGateway(credentials: credentials, client: client);
    final models = await gateway.listModels(AiProviderId.openAi);
    expect(models, hasLength(3));
    expect(
      models.firstWhere((model) => model.id == 'image-public').category,
      AiModelCategory.image,
    );
    expect(
      models.firstWhere((model) => model.id == 'video-public').category,
      AiModelCategory.video,
    );
    expect(
      models.firstWhere((model) => model.id == 'gpt-public').contextLength,
      128000,
    );
    expect(requests, hasLength(1));
    expect(await credentials.hasApiKey(AiProviderId.openAi), isFalse);
    gateway.close();
  });

  test('provider metadata keeps unknown capabilities unknown', () {
    final model = AiModelChoice.fromJson(
      {'id': 'opaque-provider-model'},
      AiProviderId.openAi,
    );
    expect(model.category, AiModelCategory.unknown);
    expect(model.capabilitiesKnown, isFalse);
    expect(model.supportsTask(AiModelTask.textAnnotation), isFalse);
  });

  test('modalities distinguish text, image and video task compatibility', () {
    final image = AiModelChoice.fromJson({
      'id': 'image-model',
      'modalities': {'input': ['text'], 'output': ['image']},
    }, AiProviderId.openAi);
    final video = AiModelChoice.fromJson({
      'id': 'video-model',
      'modalities': {'input': ['text', 'image'], 'output': ['video']},
    }, AiProviderId.openAi);
    final chat = AiModelChoice.fromJson({
      'id': 'chat-model',
      'modalities': {'input': ['text'], 'output': ['text']},
    }, AiProviderId.openAi);

    expect(image.category, AiModelCategory.image);
    expect(video.category, AiModelCategory.video);
    expect(chat.category, AiModelCategory.text);
    expect(image.supportsTask(AiModelTask.textAnnotation), isFalse);
    expect(video.supportsTask(AiModelTask.textAnnotation), isFalse);
    expect(chat.supportsTask(AiModelTask.textAnnotation), isTrue);
    expect(image.supportsTask(AiModelTask.imageGeneration), isTrue);
    expect(video.supportsTask(AiModelTask.videoGeneration), isTrue);
  });

  test('gateway rejects incompatible model capabilities before making a request', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.openAi, 'mock-key');
    await credentials.saveCloudConsent(true);
    var requests = 0;
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests++;
        return http.Response(jsonEncode({
          'choices': [{'message': {'content': 'should not be called'}}]
        }), 200);
      }),
    );

    await expectLater(
      gateway.complete(
        AiProviderId.openAi,
        modelId: 'image-model',
        prompt: 'Annotate this transcript',
        requiredTask: AiModelTask.textAnnotation,
        modelCapabilities: AiModelChoice(
          id: 'image-model',
          provider: AiProviderId.openAi,
          category: AiModelCategory.image,
          inputModalities: const ['text'],
          outputModalities: const ['image'],
          capabilitiesKnown: true,
        ),
      ),
      throwsA(isA<StateError>()),
    );
    expect(requests, 0);
    gateway.close();
  });

  test('text annotation requires a successful prior text completion test', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.openAi, 'mock-key');
    await credentials.saveCloudConsent(true);
    var requests = 0;
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests++;
        return http.Response(jsonEncode({
          'choices': [{'message': {'content': 'OK'}}]
        }), 200);
      }),
    );
    final unverified = AiModelChoice(
      id: 'chat-model',
      provider: AiProviderId.openAi,
      category: AiModelCategory.text,
      inputModalities: const ['text'],
      outputModalities: const ['text'],
      capabilitiesKnown: true,
    );
    await expectLater(
      gateway.complete(
        AiProviderId.openAi,
        modelId: 'chat-model',
        prompt: 'Annotate',
        requiredTask: AiModelTask.textAnnotation,
        modelCapabilities: unverified,
      ),
      throwsA(isA<StateError>()),
    );
    expect(requests, 0);

    await gateway.complete(
      AiProviderId.openAi,
      modelId: 'chat-model',
      prompt: 'Annotate',
      requiredTask: AiModelTask.textAnnotation,
      modelCapabilities: unverified.copyWith(textCompletionVerified: true),
    );
    expect(requests, 1);
    gateway.close();
  });

  test('API key format and insecure remote endpoints are rejected', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await expectLater(
      credentials.saveApiKey(AiProviderId.openAi, 'key\r\nforged-header'),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      credentials.saveSelectedModel(AiProviderId.openAi, 'model\nheader'),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      credentials.saveBaseUrl(
        AiProviderId.compatible,
        'http://public-provider.example/v1',
      ),
      throwsA(isA<FormatException>()),
    );
    await credentials.saveBaseUrl(
      AiProviderId.compatible,
      'http://10.0.2.2:8080/v1/',
    );
  });

  test('OpenAI models list and test completion use account-visible IDs', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    await credentials.saveApiKey(AiProviderId.openAi, 'mock-openai-key');
    await credentials.saveCloudConsent(true);
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/models')) {
        return http.Response(jsonEncode({
          'data': [
            {'id': 'gpt-6.1-model', 'object': 'model'},
            {'id': 'embedding-only-model'},
          ],
        }), 200);
      }
      return http.Response(jsonEncode({
        'choices': [
          {'message': {'role': 'assistant', 'content': 'CUTAWAN OK'}}
        ],
      }), 200);
    });
    final gateway = AiModelGateway(credentials: credentials, client: client);
    final models = await gateway.listModels(AiProviderId.openAi);
    expect(models.map((model) => model.id), contains('gpt-6.1-model'));
    expect(requests.first.url.path, '/v1/models');
    final reply = await gateway.testModel(
      AiProviderId.openAi,
      modelId: 'gpt-6.1-model',
    );
    expect(reply, 'CUTAWAN OK');
    expect(requests.last.url.path, '/v1/chat/completions');
    expect(requests.last.headers['authorization'], 'Bearer mock-openai-key');
    gateway.close();
  });

  test('Gemini uses the official host and falls back to GenerateContent', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    await credentials.saveApiKey(AiProviderId.gemini, 'mock-gemini-key');
    await credentials.saveCloudConsent(true);
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/models')) {
        return http.Response(jsonEncode({
          'models': [
            {
              'name': 'models/gemini-3-flash',
              'displayName': 'Gemini 3 Flash',
              'supportedGenerationMethods': ['generateContent'],
            }
          ],
        }), 200);
      }
      if (request.url.path.endsWith('/interactions')) {
        return http.Response(jsonEncode({
          'error': {'code': 'NOT_FOUND'}
        }), 404);
      }
      return http.Response(jsonEncode({
        'candidates': [{
          'content': {'parts': [{'text': 'Gemini OK'}]}
        }]
      }), 200);
    });
    final gateway = AiModelGateway(credentials: credentials, client: client);
    final models = await gateway.listModels(AiProviderId.gemini);
    expect(models.single.id, 'gemini-3-flash');
    final reply = await gateway.testModel(
      AiProviderId.gemini,
      modelId: 'gemini-3-flash',
    );
    expect(reply, 'Gemini OK');
    expect(
      requests.last.url.path,
      '/v1beta/models/gemini-3-flash:generateContent',
    );
    expect(
      requests.last.headers['x-goog-api-key'],
      'mock-gemini-key',
    );
    expect(requests.last.headers.containsKey('authorization'), isFalse);
    gateway.close();
  });

  test('Hugging Face lists models and reports free provider metadata', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    await credentials.saveApiKey(AiProviderId.huggingFace, 'mock-hf-token');
    await credentials.saveCloudConsent(true);
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/models')) {
        return http.Response(jsonEncode({
          'data': [
            {
              'id': 'Qwen/Qwen3-32B',
              'providers': [
                {'provider': 'test-provider', 'is_free': true, 'context_length': 32768}
              ],
            }
          ],
        }), 200);
      }
      return http.Response(jsonEncode({
        'choices': [{'message': {'content': 'HF OK'}}]
      }), 200);
    });
    final gateway = AiModelGateway(credentials: credentials, client: client);
    final models = await gateway.listModels(AiProviderId.huggingFace);
    expect(models.single.id, 'Qwen/Qwen3-32B');
    expect(models.single.isFreeTrial, isTrue);
    expect(models.single.contextLength, 32768);
    expect(
      await gateway.testModel(
        AiProviderId.huggingFace,
        modelId: models.single.id,
      ),
      'HF OK',
    );
    gateway.close();
  });

  test('Gemini cannot be redirected to an arbitrary remote hostname', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.gemini, 'mock-key');
    await credentials.saveCloudConsent(true);
    final gateway = AiModelGateway(credentials: credentials);
    await expectLater(
      gateway.listModels(
        AiProviderId.gemini,
        baseUrlOverride: 'https://evil.example/v1beta/',
      ),
      throwsA(isA<FormatException>()),
    );
    gateway.close();
  });

  test('execution mode cannot persist or restore remote without cloud consent', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    expect(await credentials.readExecutionMode(), 'local');
    expect(await credentials.hasCloudConsent(), isFalse);
    await expectLater(
      credentials.saveExecutionMode('remote'),
      throwsA(isA<StateError>()),
    );

    await credentials.saveCloudConsent(true);
    await credentials.saveExecutionMode('remote');
    expect(await credentials.readExecutionMode(), 'remote');

    // Simulate interruption after consent revocation but before mode reset.
    await credentials.saveCloudConsent(false);
    storage.values['ai.execution.mode'] = 'remote';
    expect(await credentials.readExecutionMode(), 'local');
    expect(storage.values['ai.execution.mode'], 'local');
  });

  test('gateway blocks cloud requests until consent is saved', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.openAi, 'mock-key');
    var requestCount = 0;
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requestCount++;
        return http.Response('{}', 200);
      }),
    );

    await expectLater(
      gateway.listModels(AiProviderId.openAi),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      gateway.complete(
        AiProviderId.openAi,
        modelId: 'chat-model',
        prompt: 'This text must not be sent.',
      ),
      throwsA(isA<StateError>()),
    );
    expect(requestCount, 0);
    gateway.close();
  });

  test('local compatible endpoint works without cloud consent or API key', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveBaseUrl(
      AiProviderId.compatible,
      'http://10.0.2.2:8080/v1/',
    );
    final requests = <http.Request>[];
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests.add(request);
        return http.Response(jsonEncode({
          'data': [{'id': 'local-chat-model'}],
        }), 200);
      }),
    );

    final models = await gateway.listModels(AiProviderId.compatible);
    expect(models.single.id, 'local-chat-model');
    expect(requests.single.url.host, '10.0.2.2');
    expect(requests.single.headers.containsKey('authorization'), isFalse);
    gateway.close();
  });


  test('task tool preferences are independent and default to automatic', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    expect(await credentials.readTaskTool('transcription'), 'auto');
    expect(await credentials.readTaskTool('annotation'), 'auto');
    await credentials.saveTaskTool('transcription', 'deepgram');
    await credentials.saveTaskTool('annotation', 'qwen');
    expect(await credentials.readTaskTool('transcription'), 'deepgram');
    expect(await credentials.readTaskTool('annotation'), 'qwen');
    await expectLater(
      credentials.saveTaskTool('transcription', 'qwen'),
      throwsA(isA<FormatException>()),
    );
  });

  test('Deepgram credentials, model ID, and audio consent are isolated', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    expect(await credentials.hasDeepgramApiKey(), isFalse);
    expect(await credentials.readDeepgramModel(), 'nova-3');
    expect(await credentials.hasAudioCloudConsent(), isFalse);

    await credentials.saveDeepgramApiKey('deepgram-test-token');
    await credentials.saveDeepgramModel('nova-3-general');
    await credentials.saveAudioCloudConsent(true);
    expect(await credentials.hasDeepgramApiKey(), isTrue);
    expect(await credentials.readDeepgramApiKey(), 'deepgram-test-token');
    expect(await credentials.readDeepgramModel(), 'nova-3-general');
    expect(await credentials.hasAudioCloudConsent(), isTrue);

    await credentials.deleteDeepgramApiKey();
    expect(await credentials.hasDeepgramApiKey(), isFalse);
    expect(await credentials.hasCloudConsent(), isFalse);
  });

  test('exact model ID lookup works independently of the full catalog', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    await credentials.saveApiKey(AiProviderId.openAi, 'mock-openai-key');
    await credentials.saveCloudConsent(true);
    final requests = <http.Request>[];
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests.add(request);
        return http.Response(jsonEncode({
          'id': 'gpt-4.1-mini',
          'object': 'model',
          'owned_by': 'openai',
        }), 200);
      }),
    );
    final model = await gateway.findModelById(
      AiProviderId.openAi,
      modelId: 'gpt-4.1-mini',
    );
    expect(model.id, 'gpt-4.1-mini');
    expect(requests.single.url.path, '/v1/models/gpt-4.1-mini');
    expect(requests.single.headers['authorization'], 'Bearer mock-openai-key');
    gateway.close();
  });

  test('Hugging Face exact lookup verifies Hub mapping and Router metadata', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.huggingFace, 'mock-hf-token');
    await credentials.saveCloudConsent(true);
    final requests = <http.Request>[];
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests.add(request);
        if (request.url.host == 'huggingface.co') {
          return http.Response(jsonEncode({
            'id': 'Qwen/Qwen3-32B',
            'inferenceProviderMapping': {
              'fireworks-ai': {
                'status': 'live',
                'task': 'conversational',
                'providerId': 'Qwen/Qwen3-32B',
              }
            },
          }), 200);
        }
        return http.Response(jsonEncode({
          'id': 'Qwen/Qwen3-32B',
          'object': 'model',
          'providers': [
            {
              'provider': 'fireworks-ai',
              'status': 'live',
              'is_free': true,
              'context_length': 32768,
            }
          ],
        }), 200);
      }),
    );
    final model = await gateway.findModelById(
      AiProviderId.huggingFace,
      modelId: 'Qwen/Qwen3-32B',
    );
    expect(model.id, 'Qwen/Qwen3-32B');
    expect(model.isFreeTrial, isTrue);
    expect(model.contextLength, 32768);
    expect(model.isAvailableForInference, isTrue);
    expect(model.inferenceProviders, ['fireworks-ai']);
    expect(requests, hasLength(2));
    expect(requests[0].url.host, 'huggingface.co');
    expect(requests[0].url.path, '/api/models/Qwen/Qwen3-32B');
    expect(
      requests[0].url.queryParameters['expand'],
      'inferenceProviderMapping',
    );
    expect(requests[0].headers['authorization'], 'Bearer mock-hf-token');
    expect(requests[1].url.host, 'router.huggingface.co');
    expect(requests[1].url.path, '/v1/models/Qwen/Qwen3-32B');
    expect(requests[1].url.queryParameters, isEmpty);
    expect(requests[1].headers['authorization'], 'Bearer mock-hf-token');
    gateway.close();
  });

  test('Hugging Face cross-checks provider catalog when Hub mapping is empty', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.huggingFace, 'mock-hf-token');
    await credentials.saveCloudConsent(true);
    final requests = <http.Request>[];
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/models/deepseek-ai/DeepSeek-R1') {
          return http.Response(jsonEncode({
            'id': 'deepseek-ai/DeepSeek-R1',
            'inferenceProviderMapping': <String, dynamic>{},
          }), 200);
        }
        if (request.url.path == '/api/models') {
          expect(request.url.queryParameters['inference_provider'], 'all');
          expect(request.url.queryParameters['search'], 'deepseek-ai/DeepSeek-R1');
          return http.Response(jsonEncode([
            {
              'id': 'deepseek-ai/DeepSeek-R1',
              'inferenceProviderMapping': {
                'fireworks-ai': {
                  'status': 'live',
                  'task': 'conversational',
                  'providerId': 'deepseek-ai/DeepSeek-R1',
                }
              },
            }
          ]), 200);
        }
        expect(request.url.host, 'router.huggingface.co');
        return http.Response(jsonEncode({
          'id': 'deepseek-ai/DeepSeek-R1',
          'object': 'model',
          'providers': [
            {
              'provider': 'fireworks-ai',
              'status': 'live',
              'context_length': 65536,
            }
          ],
        }), 200);
      }),
    );

    final model = await gateway.findModelById(
      AiProviderId.huggingFace,
      modelId: 'deepseek-ai/DeepSeek-R1',
    );
    expect(model.id, 'deepseek-ai/DeepSeek-R1');
    expect(model.isAvailableForInference, isTrue);
    expect(model.inferenceProviders, ['fireworks-ai']);
    expect(requests, hasLength(3));
    gateway.close();
  });

  test('Hugging Face returns a Hub candidate when the Router does not serve it', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.huggingFace, 'mock-hf-token');
    await credentials.saveCloudConsent(true);
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        if (request.url.path.startsWith('/api/models/')) {
          return http.Response(jsonEncode({
            'id': 'owner/model-without-provider',
            'inferenceProviderMapping': <String, dynamic>{},
          }), 200);
        }
        if (request.url.path == '/api/models') {
          return http.Response('[]', 200);
        }
        return http.Response(
          jsonEncode({'error': {'message': 'Model not served'}}),
          404,
        );
      }),
    );

    final model = await gateway.findModelById(
      AiProviderId.huggingFace,
      modelId: 'owner/model-without-provider',
    );
    expect(model.id, 'owner/model-without-provider');
    expect(model.isAvailableForInference, isFalse);
    expect(model.inferenceProviders, isEmpty);
    gateway.close();
  });


  test('provider catalog exposes official API-key creation pages', () {
    expect(
      AiProviderCatalog.byId(AiProviderId.openAi).keyCreationUrl,
      'https://platform.openai.com/api-keys',
    );
    expect(
      AiProviderCatalog.byId(AiProviderId.gemini).keyCreationUrl,
      'https://aistudio.google.com/app/apikey',
    );
    expect(
      AiProviderCatalog.byId(AiProviderId.huggingFace).keyCreationUrl,
      'https://huggingface.co/settings/tokens',
    );
    expect(
      AiProviderCatalog.byId(AiProviderId.compatible).keyCreationUrl,
      isNull,
    );
  });

  test('Gemini exact model ID uses the official model resource endpoint', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.gemini, 'mock-gemini-key');
    await credentials.saveCloudConsent(true);
    http.Request? captured;
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode({
          'name': 'models/gemini-2.5-flash',
          'displayName': 'Gemini 2.5 Flash',
          'supportedGenerationMethods': ['generateContent'],
        }), 200);
      }),
    );
    final model = await gateway.findModelById(
      AiProviderId.gemini,
      modelId: 'gemini-2.5-flash',
    );
    expect(model.id, 'gemini-2.5-flash');
    expect(captured!.url.path, '/v1beta/models/gemini-2.5-flash');
    expect(captured!.headers['x-goog-api-key'], 'mock-gemini-key');
    expect(captured!.url.queryParameters, isEmpty);
    gateway.close();
  });

  test('Gemini rejects a model resource without a supported chat generation method', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    await credentials.saveApiKey(AiProviderId.gemini, 'mock-gemini-key');
    await credentials.saveCloudConsent(true);
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async => http.Response(jsonEncode({
        'name': 'models/gemini-embedding-001',
        'displayName': 'Gemini Embedding',
        'supportedGenerationMethods': ['embedContent'],
      }), 200)),
    );

    await expectLater(
      gateway.findModelById(
        AiProviderId.gemini,
        modelId: 'gemini-embedding-001',
      ),
      throwsA(isA<FormatException>()),
    );
    gateway.close();
  });

  test('compatible exact model lookup honors a just-entered local base URL', () async {
    final credentials = AiCredentialStore(storage: MemorySecretStorage());
    http.Request? captured;
    final gateway = AiModelGateway(
      credentials: credentials,
      client: MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode({'id': 'local-chat-model'}), 200);
      }),
    );
    final model = await gateway.findModelById(
      AiProviderId.compatible,
      modelId: 'local-chat-model',
      baseUrlOverride: 'http://10.0.2.2:8080/v1/',
    );
    expect(model.id, 'local-chat-model');
    expect(captured!.url.host, '10.0.2.2');
    expect(captured!.url.path, '/v1/models/local-chat-model');
    gateway.close();
  });

  test('deleting a provider model removes only that provider selection', () async {
    final storage = MemorySecretStorage();
    final credentials = AiCredentialStore(storage: storage);
    await credentials.saveSelectedModel(AiProviderId.openAi, 'chat-model');
    await credentials.saveSelectedModel(AiProviderId.gemini, 'gemini-model');
    await credentials.deleteSelectedModel(AiProviderId.openAi);
    expect(await credentials.readSelectedModel(AiProviderId.openAi), isNull);
    expect(
      await credentials.readSelectedModel(AiProviderId.gemini),
      'gemini-model',
    );
  });
}
