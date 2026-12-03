import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cutawan_mobile/screens/home_shell/models_page.dart';
import 'package:cutawan_mobile/services/ai_model_gateway.dart';
import 'package:cutawan_mobile/services/ai_model_library_store.dart';
import 'package:cutawan_mobile/services/android_video_picker.dart';
import 'package:cutawan_mobile/theme/cutawan_theme.dart';

class _MemoryCredentialStorage implements AiSecretStorage {
  final Map<String, String> values = {};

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

class _ControlledLookupGateway extends AiModelGateway {
  _ControlledLookupGateway({
    required AiCredentialStore credentials,
    required this.lookup,
  }) : super(credentials: credentials);

  final Completer<AiModelChoice> lookup;
  AiProviderId? requestedProvider;
  String? requestedModelId;

  @override
  Future<AiModelChoice> findModelById(
    AiProviderId provider, {
    required String modelId,
    String? baseUrlOverride,
  }) {
    requestedProvider = provider;
    requestedModelId = modelId;
    return lookup.future;
  }

  @override
  void close() {}
}

void setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
}

Future<void> reveal(WidgetTester tester, Finder target) async {
  final list = find.byKey(const ValueKey('models-center-list'));
  for (var attempt = 0; attempt < 32 && target.evaluate().isEmpty; attempt++) {
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'help copy collapses to one line, expands on tap, and key shortcut opens the official provider page',
    (tester) async {
      setPhoneViewport(tester);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const channel = MethodChannel('com.cutawan.mobile/media');
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return true;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      final credentials = AiCredentialStore(
        storage: _MemoryCredentialStorage(),
      );
      final gateway = AiModelGateway(credentials: credentials);

      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.dark(),
          home: ModelsPage(
            modelLibrary: AiModelLibraryStore.inMemory(),
            credentials: credentials,
            gateway: gateway,
            checkWhisperInstalled: () async => false,
            checkQwenInstalled: () async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final help = find.byKey(const ValueKey('models-help-task-tools'));
      await reveal(tester, help);
      Finder helpText() => find.descendant(of: help, matching: find.byType(Text)).first;

      expect(tester.widget<Text>(helpText()).maxLines, 1);
      await tester.tap(help);
      await tester.pump(const Duration(milliseconds: 260));
      expect(tester.widget<Text>(helpText()).maxLines, isNull);

      await tester.tap(help);
      await tester.pump(const Duration(milliseconds: 260));
      expect(tester.widget<Text>(helpText()).maxLines, 1);

      final getKey = find.byKey(const ValueKey('provider-get-api-key'));
      await reveal(tester, getKey);
      await tester.tap(getKey);
      await tester.pump();

      final opened = calls.where((call) => call.method == 'openExternalUrl');
      expect(opened, hasLength(1));
      expect(
        (opened.single.arguments as Map)['url'],
        'https://platform.openai.com/api-keys',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Hugging Face exact model lookup shows progress and success beside the search control',
    (tester) async {
      setPhoneViewport(tester);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const channel = MethodChannel('com.cutawan.mobile/media');
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return true;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      final credentials = AiCredentialStore(
        storage: _MemoryCredentialStorage(),
      );
      await credentials.saveApiKey(AiProviderId.huggingFace, 'hf-test-token');
      await credentials.saveCloudConsent(true);
      final completer = Completer<AiModelChoice>();
      final gateway = _ControlledLookupGateway(
        credentials: credentials,
        lookup: completer,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.dark(),
          home: ModelsPage(
            modelLibrary: AiModelLibraryStore.inMemory(),
            credentials: credentials,
            gateway: gateway,
            checkWhisperInstalled: () async => false,
            checkQwenInstalled: () async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final providerPicker = find.byType(DropdownButtonFormField<AiProviderId>);
      await reveal(tester, providerPicker);
      await tester.tap(providerPicker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hugging Face Inference Providers').last);
      await tester.pumpAndSettle();

      final getKey = find.byKey(const ValueKey('provider-get-api-key'));
      await reveal(tester, getKey);
      await tester.tap(getKey);
      await tester.pump();
      final opened = calls.where((call) => call.method == 'openExternalUrl');
      expect(opened, hasLength(1));
      expect(
        (opened.single.arguments as Map)['url'],
        'https://huggingface.co/settings/tokens',
      );

      final modelIdField = find.byKey(const ValueKey('provider-exact-model-id'));
      await reveal(tester, modelIdField);
      await tester.enterText(modelIdField, 'deepseek-ai/DeepSeek-R1');

      final search = find.byKey(const ValueKey('provider-find-model'));
      await reveal(tester, search);
      await tester.tap(search);
      await tester.pump(const Duration(milliseconds: 80));

      expect(gateway.requestedProvider, AiProviderId.huggingFace);
      expect(gateway.requestedModelId, 'deepseek-ai/DeepSeek-R1');
      expect(find.text('جارٍ البحث عن النموذج…'), findsOneWidget);

      completer.complete(
        const AiModelChoice(
          id: 'deepseek-ai/DeepSeek-R1',
          provider: AiProviderId.huggingFace,
          label: 'DeepSeek R1',
          isFreeTrial: false,
        ),
      );
      await tester.pumpAndSettle();

      final candidate = find.byKey(
        const ValueKey('provider-model-candidate'),
      );
      expect(candidate, findsOneWidget);
      expect(find.text('deepseek-ai/DeepSeek-R1'), findsWidgets);
      expect(
        find.byKey(const ValueKey('provider-add-model-candidate')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('provider-cancel-model-candidate')),
        findsOneWidget,
      );
      expect(
        await credentials.readSelectedModel(AiProviderId.huggingFace),
        isNull,
        reason: 'Discovery must not save a model before the user confirms Add.',
      );

      final cancelCandidate = find.byKey(
        const ValueKey('provider-cancel-model-candidate'),
      );
      await reveal(tester, cancelCandidate);
      await tester.tap(cancelCandidate);
      await tester.pumpAndSettle();
      expect(candidate, findsNothing);
      expect(
        await credentials.readSelectedModel(AiProviderId.huggingFace),
        isNull,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'adding an exact model requires an explicit confirmation',
    (tester) async {
      setPhoneViewport(tester);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = _MemoryCredentialStorage();
      final credentials = AiCredentialStore(storage: storage);
      await credentials.saveApiKey(AiProviderId.openAi, 'mock-openai-key');
      await credentials.saveCloudConsent(true);
      final completer = Completer<AiModelChoice>();
      final gateway = _ControlledLookupGateway(
        credentials: credentials,
        lookup: completer,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.dark(),
          home: ModelsPage(
            modelLibrary: AiModelLibraryStore.inMemory(),
            credentials: credentials,
            gateway: gateway,
            checkWhisperInstalled: () async => false,
            checkQwenInstalled: () async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final modelIdField = find.byKey(const ValueKey('provider-exact-model-id'));
      await reveal(tester, modelIdField);
      await tester.enterText(modelIdField, 'gpt-6-mini');

      final search = find.byKey(const ValueKey('provider-find-model'));
      await reveal(tester, search);
      await tester.tap(search);
      await tester.pump(const Duration(milliseconds: 80));
      completer.complete(
        const AiModelChoice(
          id: 'gpt-6-mini',
          provider: AiProviderId.openAi,
          label: 'GPT-6 Mini',
        ),
      );
      await tester.pumpAndSettle();

      expect(
        await credentials.readSelectedModel(AiProviderId.openAi),
        isNull,
      );
      final addCandidate = find.byKey(
        const ValueKey('provider-add-model-candidate'),
      );
      await reveal(tester, addCandidate);
      await tester.tap(addCandidate);
      await tester.pumpAndSettle();

      expect(find.text('تأكيد إضافة النموذج'), findsOneWidget);
      expect(
        await credentials.readSelectedModel(AiProviderId.openAi),
        isNull,
        reason: 'The confirmation dialog must appear before persistence.',
      );

      await tester.tap(find.text('إضافة').last);
      await tester.pumpAndSettle();

      expect(
        await credentials.readSelectedModel(AiProviderId.openAi),
        'gpt-6-mini',
      );
      expect(find.byKey(const ValueKey('provider-model-candidate')), findsNothing);
      final testModelAction =
          find.byKey(const ValueKey('provider-test-model'));
      await reveal(tester, testModelAction);
      expect(testModelAction, findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test('external key URLs are limited to approved HTTPS provider domains', () async {
    const channel = MethodChannel('com.cutawan.mobile/media');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    await expectLater(
      AndroidVideoPicker.openExternalUrl('https://example.com/key'),
      throwsA(isA<FormatException>()),
    );
    expect(calls, isEmpty);

    await AndroidVideoPicker.openExternalUrl(
      'https://huggingface.co/settings/tokens',
    );
    expect(calls, hasLength(1));
    expect(calls.single.method, 'openExternalUrl');
  });

  testWidgets(
    'saved model categories are visible and filtering selects only the chosen category',
    (tester) async {
      setPhoneViewport(tester);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final library = AiModelLibraryStore.inMemory();
      await library.upsertAll([
        AiModelChoice.fromPublicCatalog(
          'public-chat',
          {
            'name': 'Public Chat',
            'modalities': {'input': ['text'], 'output': ['text']},
          },
          AiProviderId.openAi,
        ),
        AiModelChoice.fromPublicCatalog(
          'public-image',
          {
            'name': 'Public Image',
            'modalities': {'input': ['text'], 'output': ['image']},
          },
          AiProviderId.openAi,
        ),
      ], source: 'public_catalog');

      final credentials = AiCredentialStore(
        storage: _MemoryCredentialStorage(),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.dark(),
          home: ModelsPage(
            modelLibrary: library,
            credentials: credentials,
            checkWhisperInstalled: () async => false,
            checkQwenInstalled: () async => false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final list = find.byKey(const ValueKey('models-center-list'));
      final categoryChip = find.byKey(const ValueKey('model-category-image'));
      for (var attempt = 0;
          attempt < 32 && categoryChip.evaluate().isEmpty;
          attempt++) {
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      expect(categoryChip, findsOneWidget);
      await tester.tap(categoryChip);
      await tester.pumpAndSettle();

      expect(find.text('Public Image'), findsOneWidget);
      expect(find.text('Public Chat'), findsNothing);
      expect(find.text('توليد الصور'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

}
