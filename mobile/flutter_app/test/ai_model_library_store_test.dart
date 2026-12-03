import 'dart:io';

import 'package:cutawan_mobile/services/ai_model_gateway.dart';
import 'package:cutawan_mobile/services/ai_model_library_store.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemorySecrets implements AiSecretStorage {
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
  group('AiModelLibraryStore', () {
    test('model metadata persists independently when provider credentials are deleted', () async {
      final directory = await Directory.systemTemp.createTemp('cutawan-model-library-');
      addTearDown(() => directory.delete(recursive: true));
      final secrets = _MemorySecrets();
      final credentials = AiCredentialStore(storage: secrets);
      final library = AiModelLibraryStore(
        directoryProvider: () async => directory,
      );
      final model = AiModelChoice.fromPublicCatalog(
        'gpt-public-text',
        {
          'name': 'Public text',
          'modalities': {'input': ['text'], 'output': ['text']},
        },
        AiProviderId.openAi,
      );

      await library.upsert(model, source: 'public_catalog');
      await credentials.saveApiKey(AiProviderId.openAi, 'temporary-secret');
      await credentials.deleteApiKey(AiProviderId.openAi);

      final reopened = AiModelLibraryStore(
        directoryProvider: () async => directory,
      );
      final saved = await reopened.find(AiProviderId.openAi, model.id);
      expect(saved, isNotNull);
      expect(saved!.model.displayName, 'Public text');
      expect(saved.model.supportsTask(AiModelTask.textAnnotation), isTrue);
      expect(await credentials.hasApiKey(AiProviderId.openAi), isFalse);
    });

    test('partial provider refresh never erases stronger model metadata', () async {
      final library = AiModelLibraryStore.inMemory();
      final detailed = AiModelChoice.fromPublicCatalog(
        'model-a',
        {
          'name': 'Detailed',
          'modalities': {'input': ['text'], 'output': ['text']},
        },
        AiProviderId.openAi,
      );
      await library.upsert(detailed, source: 'public_catalog');
      await library.markTextCompletionVerified(AiProviderId.openAi, 'model-a');

      await library.upsert(
        const AiModelChoice(id: 'model-a', provider: AiProviderId.openAi),
        source: 'provider_account',
      );

      final record = await library.find(AiProviderId.openAi, 'model-a');
      expect(record, isNotNull);
      expect(record!.model.category, AiModelCategory.text);
      expect(record.model.capabilitiesKnown, isTrue);
      expect(record.model.textCompletionVerified, isTrue);
      expect(record.source, 'provider_account');
    });

    test('unknown models cannot be used for annotation until text completion succeeds', () async {
      final library = AiModelLibraryStore.inMemory();
      await library.upsert(
        const AiModelChoice(id: 'unknown-model', provider: AiProviderId.openAi),
        source: 'manual_exact_id',
      );
      expect(
        await library.canUseForTask(
          AiProviderId.openAi,
          'unknown-model',
          AiModelTask.textAnnotation,
        ),
        isFalse,
      );
      await library.markTextCompletionVerified(AiProviderId.openAi, 'unknown-model');
      expect(
        await library.canUseForTask(
          AiProviderId.openAi,
          'unknown-model',
          AiModelTask.textAnnotation,
        ),
        isTrue,
      );
    });

    test('image and video models remain categorized and cannot be used for annotation', () async {
      final library = AiModelLibraryStore.inMemory();
      final image = AiModelChoice.fromPublicCatalog(
        'image-model',
        {'modalities': {'input': ['text'], 'output': ['image']}},
        AiProviderId.openAi,
      );
      final video = AiModelChoice.fromPublicCatalog(
        'video-model',
        {'modalities': {'input': ['text', 'image'], 'output': ['video']}},
        AiProviderId.openAi,
      );
      await library.upsertAll([image, video], source: 'public_catalog');

      expect(
        await library.canUseForTask(AiProviderId.openAi, image.id, AiModelTask.textAnnotation),
        isFalse,
      );
      expect(
        await library.canUseForTask(AiProviderId.openAi, video.id, AiModelTask.textAnnotation),
        isFalse,
      );
      expect(
        (await library.list(provider: AiProviderId.openAi, category: AiModelCategory.image))
            .single.model.id,
        image.id,
      );
      await expectLater(
        library.markTextCompletionVerified(AiProviderId.openAi, image.id),
        throwsA(isA<StateError>()),
      );
    });

    test('concurrent upserts are serialized without losing independent records', () async {
      final library = AiModelLibraryStore.inMemory();
      await Future.wait([
        library.upsert(
          const AiModelChoice(id: 'one', provider: AiProviderId.openAi),
          source: 'manual',
        ),
        library.upsert(
          const AiModelChoice(id: 'two', provider: AiProviderId.gemini),
          source: 'manual',
        ),
      ]);
      final all = await library.list();
      expect(all.map((record) => record.model.id), containsAll(['one', 'two']));
    });

    test('model capabilities survive JSON serialization', () {
      final model = AiModelChoice.fromPublicCatalog(
        'audio-model',
        {
          'modalities': {'input': ['audio'], 'output': ['text']},
        },
        AiProviderId.openAi,
      );
      final restored = AiModelChoice.fromStorageJson(model.toStorageJson());
      expect(restored.category, AiModelCategory.audio);
      expect(restored.inputModalities, ['audio']);
      expect(restored.outputModalities, ['text']);
      expect(restored.capabilitiesKnown, isTrue);
    });
  });
}
