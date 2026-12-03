import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cutawan_mobile/domain/project_contract.dart';
import 'package:cutawan_mobile/screens/device_acceptance_page.dart';
import 'package:cutawan_mobile/screens/features/dashboard_page.dart';
import 'package:cutawan_mobile/screens/features/settings_page.dart';
import 'package:cutawan_mobile/screens/home_shell/models_page.dart';
import 'package:cutawan_mobile/services/ai_model_gateway.dart';
import 'package:cutawan_mobile/services/ai_model_library_store.dart';
import 'package:cutawan_mobile/services/app_preferences_store.dart';
import 'package:cutawan_mobile/services/device_acceptance_service.dart';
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

class _CountingDeviceAcceptanceService extends DeviceAcceptanceService {
  int calls = 0;

  @override
  Future<Map<String, Object?>> collect() async {
    calls++;
    return <String, Object?>{
      'manufacturer': 'HONOR',
      'model': 'X9c',
      'androidRelease': '16',
      'androidSdk': 36,
      'deviceClass': 'physical-candidate',
      'physicalDeviceManualConfirmationStatus': 'not-verified',
      'diagnosticCollectionScope':
          'device-metadata-and-temporary-keystore-self-test',
      'physicalMediaTestsExecuted': false,
      'diagnosticBaselineStatus': 'ready-for-physical-media-tests',
      'diagnosticMissingFields': <String>[],
      'appVersionName': '0.2.0',
      'appVersionCode': 2,
      'cpuCoreCount': 8,
      'buildSha': '1234567890abcdef1234567890abcdef12345678',
      'buildIdentityPinned': true,
      'totalMemoryBytes': 8 * 1024 * 1024 * 1024,
      'availableMemoryBytes': 4 * 1024 * 1024 * 1024,
      'availableStorageBytes': 20 * 1024 * 1024 * 1024,
      'processPssKb': 256000,
      'processPrivateDirtyKb': 180000,
      'lowMemory': false,
      'batteryPercent': 80,
      'batteryTemperatureTenthsC': 320,
      'thermalStatus': 0,
      'collectedAtUtc': '2026-11-23T00:00:00.000Z',
      'mediaCorpusStatus': 'not-collected',
      'speechQualityStatus': 'not-collected',
      'candidateQualityStatus': 'not-collected',
      'videoFullDecodeStatus': 'not-collected-on-physical-device',
      'sustainedPerformanceStatus': 'not-collected',
      'processDeathResumeStatus': 'not-verified-on-physical-device',
      'safLifecycleStatus': 'not-verified-across-force-stop',
      'secureStorageRoundTrip': 'passed',
      'secureStorageCanaryDeleted': true,
      'keystoreLifecycleStatus': 'single-install-round-trip-only',
      'networkConsentEndToEndStatus': 'not-verified-on-physical-device',
      'phase10Acceptance': 'incomplete-device-and-media-evidence-required',
    };
  }
}

class _StaticAiModelGateway extends AiModelGateway {
  _StaticAiModelGateway({required super.credentials});

  int listCalls = 0;
  int testCalls = 0;

  @override
  Future<List<AiModelChoice>> listModels(
    AiProviderId provider, {
    String? apiKeyOverride,
    String? baseUrlOverride,
  }) async {
    listCalls++;
    return [
      AiModelChoice(
        id: 'cutawan-test-model',
        provider: provider,
        label: 'CUTAWAN test model',
      ),
    ];
  }

  @override
  Future<AiModelChoice> findModelById(
    AiProviderId provider, {
    required String modelId,
    String? baseUrlOverride,
  }) async {
    return AiModelChoice(
      id: modelId,
      provider: provider,
      label: 'CUTAWAN test model',
    );
  }

  @override
  Future<String> testModel(
    AiProviderId provider, {
    required String modelId,
    String? apiKeyOverride,
    String? baseUrlOverride,
  }) async {
    testCalls++;
    return 'CUTAWAN test model passed';
  }

  @override
  void close() {}
}


Future<void> _focusAndActivate(
  WidgetTester tester,
  Finder target,
) async {
  final focusNode = Focus.of(tester.element(target));
  focusNode.requestFocus();
  await tester.pump();

  expect(
    FocusManager.instance.primaryFocus,
    same(focusNode),
    reason: 'The selected page control must receive keyboard focus.',
  );

  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pump();
}


Future<void> _tabUntilFocused(
  WidgetTester tester,
  Finder target, {
  int maxTabs = 48,
}) async {
  var reached = false;

  for (var index = 0; index < maxTabs; index++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    final focused = tester
            .getSemantics(target)
            .flagsCollection
            .isFocused
            .toBoolOrNull() ==
        true;
    if (focused) {
      reached = true;
      break;
    }
  }

  expect(
    reached,
    isTrue,
    reason:
        'Natural Tab traversal did not focus the requested page action: ${target.describeMatch(Plurality.one)}',
  );
  expect(
    FocusManager.instance.highlightMode,
    FocusHighlightMode.traditional,
    reason: 'Keyboard navigation must activate the visible focus mode.',
  );
  expect(
    tester
        .getSemantics(target)
        .flagsCollection
        .isFocused
        .toBoolOrNull(),
    isTrue,
    reason: 'The current focused action must expose its focused semantics state.',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Dashboard create action supports focus and Enter activation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var createCalls = 0;
    final projects = ValueNotifier<List<CutawanProject>>([]);

    await tester.pumpWidget(
      MaterialApp(
        theme: CutawanTheme.light(),
        home: Scaffold(
          body: DashboardPage(
            projects: projects,
            onCreate: () => createCalls++,
            onOpenJobs: () {},
            onOpenReview: () {},
            onOpenProject: (_) {},
            storageUsageBytes: () async => 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _focusAndActivate(tester, find.text('إنشاء مشروع جديد'));

    expect(createCalls, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    projects.dispose();
  });

  testWidgets('Settings diagnostics route supports focus and Enter activation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var diagnosticsCalls = 0;
    final store = AppPreferencesStore.inMemory();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: CutawanTheme.light(),
        home: SettingsPage(
          store: store,
          onDiagnostics: () => diagnosticsCalls++,
          onModels: () {},
        ),
      ),
    );
    await tester.pump();

    final diagnostics = find.text('تشخيص الجهاز');
    await tester.scrollUntilVisible(
      diagnostics,
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    await _focusAndActivate(tester, diagnostics);

    expect(diagnosticsCalls, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'Models Center local-model refresh supports focus and Enter activation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var whisperChecks = 0;
    var qwenChecks = 0;
    final credentials = AiCredentialStore(
      storage: _MemoryCredentialStorage(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: CutawanTheme.dark(),
        home: ModelsPage(
          credentials: credentials,
          checkWhisperInstalled: () async {
            whisperChecks++;
            return false;
          },
          checkQwenInstalled: () async {
            qwenChecks++;
            return false;
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final refresh = find.text('تحديث حالة النماذج');
    await tester.scrollUntilVisible(
      refresh,
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    final whisperBefore = whisperChecks;
    final qwenBefore = qwenChecks;
    await _focusAndActivate(tester, refresh);
    await tester.pump(const Duration(milliseconds: 50));

    expect(whisperChecks, greaterThan(whisperBefore));
    expect(qwenChecks, greaterThan(qwenBefore));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'Device Diagnostics refresh supports focus and Enter activation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = _CountingDeviceAcceptanceService();
    await tester.pumpWidget(
      MaterialApp(
        theme: CutawanTheme.light(),
        home: DeviceAcceptancePage(service: service),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(service.calls, 1);

    final refresh = find.byTooltip('إعادة الفحص');
    final refreshIcon = find.descendant(
      of: refresh,
      matching: find.byIcon(Icons.refresh_rounded),
    );
    await _focusAndActivate(tester, refreshIcon);
    await tester.pump(const Duration(milliseconds: 50));

    expect(service.calls, 2);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Dashboard Tab traversal reaches the primary create action with visible focus',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();

      final projects = ValueNotifier<List<CutawanProject>>([]);
      addTearDown(projects.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.light(),
          home: Scaffold(
            body: DashboardPage(
              projects: projects,
              onCreate: () {},
              onOpenJobs: () {},
              onOpenReview: () {},
                  onOpenProject: (_) {},
              storageUsageBytes: () async => 0,
            ),
          ),
        ),
      );
      await tester.pump();

      await _tabUntilFocused(
        tester,
        find.byKey(const ValueKey('dashboard-create-project')),
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Settings Tab traversal reaches diagnostics with visible focus',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();
      final store = AppPreferencesStore.inMemory();
      addTearDown(store.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.light(),
          home: SettingsPage(
            store: store,
            onDiagnostics: () {},
            onModels: () {},
          ),
        ),
      );
      await tester.pump();

      await _tabUntilFocused(
        tester,
        find.ancestor(
          of: find.text('تشخيص الجهاز'),
          matching: find.byType(ListTile),
        ).first,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Models Center Tab traversal reaches local-model refresh with visible focus',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();

      final credentials = AiCredentialStore(
        storage: _MemoryCredentialStorage(),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.dark(),
          home: ModelsPage(
            credentials: credentials,
            checkWhisperInstalled: () async => false,
            checkQwenInstalled: () async => false,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final refreshLabel = find.text('تحديث حالة النماذج');
      await tester.scrollUntilVisible(
        refreshLabel,
        260,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await _tabUntilFocused(
        tester,
        find.ancestor(
          of: refreshLabel,
          matching: find.byType(TextButton),
        ).first,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Device Diagnostics Tab traversal reaches refresh with visible focus',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();

      final service = _CountingDeviceAcceptanceService();
      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.light(),
          home: DeviceAcceptancePage(service: service),
        ),
      );
      await tester.pumpAndSettle();
      expect(service.calls, 1);

      final refresh = find.ancestor(
        of: find.byTooltip('إعادة الفحص'),
        matching: find.byType(IconButton),
      ).first;
      await _tabUntilFocused(tester, refresh);

      // The production diagnostics page exposes a concise support report.
      // Its copy action is the only body control after the device summary.
      final copyReportLabel = find.text('نسخ التقرير');
      await tester.scrollUntilVisible(
        copyReportLabel,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(copyReportLabel, findsOneWidget);
      final copyReport = find.ancestor(
        of: copyReportLabel,
        matching: find.byType(FilledButton),
      ).first;
      await _tabUntilFocused(tester, copyReport);

      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );


bool primaryFocusIsWithin(WidgetTester tester, Finder target) {
  final targets = target.evaluate().toSet();
  final focusedContext = FocusManager.instance.primaryFocus?.context;
  if (focusedContext == null || targets.isEmpty) {
    return false;
  }

  var found = false;
  focusedContext.visitAncestorElements((ancestor) {
    if (targets.contains(ancestor)) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

Future<void> tabUntilFocusWithin(
  WidgetTester tester,
  Finder target, {
  int maxTabs = 64,
}) async {
  var reached = false;

  for (var index = 0; index < maxTabs; index++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    if (primaryFocusIsWithin(tester, target)) {
      reached = true;
      break;
    }
  }

  expect(
    reached,
    isTrue,
    reason:
        'Natural Tab traversal did not enter the requested composite control: '
        '${target.describeMatch(Plurality.one)}',
  );
  expect(
    FocusManager.instance.highlightMode,
    FocusHighlightMode.traditional,
    reason: 'Keyboard navigation must activate the visible focus mode.',
  );
}

Finder modelsPageList() =>
    find.byKey(const ValueKey('models-center-list'));

Future<void> revealModelsListTarget(
  WidgetTester tester,
  Finder target,
) async {
  final list = modelsPageList();
  expect(list, findsOneWidget);

  for (var attempt = 0; attempt < 28; attempt++) {
    if (target.evaluate().isNotEmpty) {
      await tester.ensureVisible(target.first);
      await tester.pumpAndSettle();
      return;
    }
    await tester.drag(list, const Offset(0, -320));
    await tester.pumpAndSettle();
  }

  expect(
    target,
    findsOneWidget,
    reason: 'The requested Models Center control was not built after scrolling.',
  );
  await tester.ensureVisible(target.first);
  await tester.pumpAndSettle();
}

Future<void> expectFullTabOrder(
  WidgetTester tester,
  List<Finder> targets, {
  int maxTabsPerTarget = 48,
  Finder? listContainer,
}) async {
  for (final target in targets) {
    if (listContainer != null) {
      await revealModelsListTarget(tester, target);
    } else {
      await tester.scrollUntilVisible(
        target,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
    }
    await _tabUntilFocused(
      tester,
      target,
      maxTabs: maxTabsPerTarget,
    );
  }
}

Finder pageTile(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(ListTile),
    ).first;

void setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
}

void resetPhoneViewport(WidgetTester tester) {
  tester.view.resetPhysicalSize();
  tester.view.resetDevicePixelRatio();
}

void fullPageTabOrderTests() {
  testWidgets('Dashboard exposes every interactive control in reading order',
      (tester) async {
    setPhoneViewport(tester);
    addTearDown(() => resetPhoneViewport(tester));
    final semantics = tester.ensureSemantics();
    final projects = ValueNotifier<List<CutawanProject>>([]);
    addTearDown(projects.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: CutawanTheme.light(),
        home: Scaffold(
          body: DashboardPage(
            projects: projects,
            onCreate: () {},
            onOpenJobs: () {},
            onOpenReview: () {},
            onOpenProject: (_) {},
            storageUsageBytes: () async => 0,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byTooltip('الإعدادات'), findsNothing);
    await expectFullTabOrder(tester, [
      find.byKey(const ValueKey('dashboard-create-project')),
      find.byKey(const ValueKey('dashboard-refresh-storage')),
      pageTile('المهام والمشاريع'),
      pageTile('المراجعة والتحرير'),
      find.ancestor(
        of: find.text('عرض الكل'),
        matching: find.byType(TextButton),
      ).first,
    ]);

    expect(tester.takeException(), isNull);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Settings exposes navigation, theme and accessibility controls in order',
      (tester) async {
    setPhoneViewport(tester);
    addTearDown(() => resetPhoneViewport(tester));
    final semantics = tester.ensureSemantics();
    final store = AppPreferencesStore.inMemory();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: CutawanTheme.light(),
        home: SettingsPage(
          store: store,
          onDiagnostics: () {},
          onModels: () {},
        ),
      ),
    );
    await tester.pump();

    await expectFullTabOrder(tester, [
      pageTile('تشخيص الجهاز'),
      pageTile('مركز النماذج'),
      find.byKey(const ValueKey('settings-theme-system')),
      find.byKey(const ValueKey('settings-theme-light')),
      find.byKey(const ValueKey('settings-theme-dark')),
      find.byKey(const ValueKey('settings-reduce-motion')),
    ]);

    expect(tester.takeException(), isNull);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Models Center exposes local and remote controls in reading order',
      (tester) async {
    setPhoneViewport(tester);
    addTearDown(() => resetPhoneViewport(tester));
    final semantics = tester.ensureSemantics();
    final credentials = AiCredentialStore(
      storage: _MemoryCredentialStorage(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: CutawanTheme.dark(),
        home: ModelsPage(
          credentials: credentials,
          checkWhisperInstalled: () async => false,
          checkQwenInstalled: () async => false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    for (final modelTitle in [
      'Whisper Base متعدد اللغات',
      'Qwen2.5-0.5B-Instruct Q4_K_M',
    ]) {
      final titleFinder = find.text(modelTitle);
      await revealModelsListTarget(tester, titleFinder);
      final modelCard = find.ancestor(
        of: titleFinder,
        matching: find.byType(Card),
      ).first;
      final installButton = find.descendant(
        of: modelCard,
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton,
        ),
      ).first;
      await _tabUntilFocused(tester, installButton, maxTabs: 64);
    }

    // Build the lazy list item before entering the composite control.
    final segment = find.byType(SegmentedButton<String>);
    await revealModelsListTarget(tester, segment);
    await tabUntilFocusWithin(tester, segment);

    await expectFullTabOrder(tester, [
      find.ancestor(
        of: find.text('السماح بإرسال نص التفريغ إلى مزوّد خارجي'),
        matching: find.byType(CheckboxListTile),
      ),
      find.byType(DropdownButtonFormField<AiProviderId>),
      find.byKey(const ValueKey('models-help-provider')),
      find.byKey(const ValueKey('provider-get-api-key')),
      find.ancestor(
        of: find.text('حفظ'),
        matching: find.byType(FilledButton),
      ),
      find.ancestor(
        of: find.text('جلب النماذج'),
        matching: find.byType(OutlinedButton),
      ),
      find.byKey(const ValueKey('provider-exact-model-id')),
      find.byKey(const ValueKey('provider-find-model')),
      find.ancestor(
        of: find.text('تحديث حالة النماذج'),
        matching: find.byType(TextButton),
      ),
    ], maxTabsPerTarget: 64, listContainer: modelsPageList());

    expect(tester.takeException(), isNull);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });


  testWidgets(
    'Models Center exposes installed-model and saved-key removal controls',
    (tester) async {
      setPhoneViewport(tester);
      addTearDown(() => resetPhoneViewport(tester));
      final semantics = tester.ensureSemantics();
      final storage = _MemoryCredentialStorage();
      final credentials = AiCredentialStore(storage: storage);
      await credentials.saveApiKey(AiProviderId.openAi, 'test-only-api-key');

      await tester.pumpWidget(
        MaterialApp(
          theme: CutawanTheme.dark(),
          home: ModelsPage(
            credentials: credentials,
            checkWhisperInstalled: () async => true,
            checkQwenInstalled: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final modelTitle in [
        'Whisper Base متعدد اللغات',
        'Qwen2.5-0.5B-Instruct Q4_K_M',
      ]) {
        final titleFinder = find.text(modelTitle);
        await revealModelsListTarget(tester, titleFinder);
        final modelCard = find.ancestor(
          of: titleFinder,
          matching: find.byType(Card),
        ).first;
        final removeLabel = find.descendant(
          of: modelCard,
          matching: find.text('إزالة'),
        );
        expect(removeLabel, findsOneWidget);
        final removeButton = find.ancestor(
          of: removeLabel,
          matching: find.byWidgetPredicate(
            (widget) => widget is ButtonStyleButton,
          ),
        ).first;
        await _tabUntilFocused(tester, removeButton, maxTabs: 64);
      }

      final remainingControls = <({String label, Type type})>[
        (label: 'حفظ', type: FilledButton),
        (label: 'حذف المفتاح', type: TextButton),
        (label: 'جلب النماذج', type: OutlinedButton),
        (label: 'تحديث حالة النماذج', type: TextButton),
      ];
      final getApiKey = find.byKey(const ValueKey('provider-get-api-key'));
      await revealModelsListTarget(tester, getApiKey);
      await _tabUntilFocused(tester, getApiKey, maxTabs: 64);
      for (final control in remainingControls) {
        // The model center uses a lazy ListView. Build the text child first,
        // then resolve its enclosing Material button.
        final label = find.text(control.label);
        await revealModelsListTarget(tester, label);
        expect(label, findsOneWidget);
        final target = find.ancestor(
          of: label,
          matching: find.byType(control.type),
        ).first;
        await _tabUntilFocused(tester, target, maxTabs: 64);
      }

      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );


  testWidgets(
    'Models Center exposes conditional remote-model test through Tab and Enter',
    (tester) async {
      setPhoneViewport(tester);
      addTearDown(() => resetPhoneViewport(tester));
      final semantics = tester.ensureSemantics();
      final storage = _MemoryCredentialStorage();
      final credentials = AiCredentialStore(storage: storage);
      await credentials.saveApiKey(AiProviderId.openAi, 'test-only-api-key');
      await credentials.saveCloudConsent(true);
      final gateway = _StaticAiModelGateway(credentials: credentials);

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

      // Models Center is a lazy ListView; build the provider controls before
      // resolving or tapping them.
      final fetchModelsLabel = find.text('جلب النماذج');
      await revealModelsListTarget(tester, fetchModelsLabel);
      expect(fetchModelsLabel, findsOneWidget);
      await tester.tap(fetchModelsLabel);
      await tester.pumpAndSettle();
      expect(gateway.listCalls, 1);

      // Resolve an exact model ID, then require the user to confirm
      // adding the candidate before the connection-test action is enabled.
      final modelIdField =
          find.byKey(const ValueKey('provider-exact-model-id'));
      await revealModelsListTarget(tester, modelIdField);
      await tester.enterText(modelIdField, 'cutawan-test-model');

      final findModel = find.byKey(const ValueKey('provider-find-model'));
      await revealModelsListTarget(tester, findModel);
      await tester.tap(findModel);
      await tester.pumpAndSettle();
      final candidateCard =
          find.byKey(const ValueKey('provider-model-candidate'));
      await revealModelsListTarget(tester, candidateCard);
      expect(candidateCard, findsOneWidget);

      final addModel =
          find.byKey(const ValueKey('provider-add-model-candidate'));
      await revealModelsListTarget(tester, addModel);
      await tester.tap(addModel);
      await tester.pumpAndSettle();
      expect(find.text('تأكيد إضافة النموذج'), findsOneWidget);
      await tester.tap(find.text('إضافة').last);
      await tester.pumpAndSettle();

      final testModelLabel = find.text('اختبار الاتصال');
      await revealModelsListTarget(tester, testModelLabel);
      expect(testModelLabel, findsOneWidget);
      final testModelButton = find.ancestor(
        of: testModelLabel,
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton,
        ),
      ).first;
      await tabUntilFocusWithin(tester, testModelButton, maxTabs: 64);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(gateway.testCalls, 1);
      expect(tester.takeException(), isNull);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

}


  fullPageTabOrderTests();
}
