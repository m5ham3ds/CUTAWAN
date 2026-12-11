import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

enum AiProviderId { openAi, gemini, huggingFace, compatible }

enum AiApiKind { openAiChat, geminiInteractions }

enum AiModelCategory { text, image, video, audio, embedding, multimodal, other, unknown }

enum AiModelTask {
  textAnnotation,
  imageGeneration,
  videoGeneration,
  audioTranscription,
  embeddings,
}

class AiModelChoice {
  const AiModelChoice({
    required this.id,
    required this.provider,
    this.label,
    this.isFreeTrial,
    this.contextLength,
    this.isAvailableForInference,
    this.inferenceProviders = const [],
    this.category = AiModelCategory.unknown,
    this.inputModalities = const [],
    this.outputModalities = const [],
    this.capabilitiesKnown = false,
    this.textCompletionVerified = false,
  });

  final String id;
  final AiProviderId provider;
  final String? label;
  final bool? isFreeTrial;
  final int? contextLength;
  final bool? isAvailableForInference;
  final List<String> inferenceProviders;
  final AiModelCategory category;
  final List<String> inputModalities;
  final List<String> outputModalities;
  final bool capabilitiesKnown;
  final bool textCompletionVerified;

  String get displayName => label == null || label!.isEmpty ? id : label!;

  bool _hasInput(String modality) =>
      inputModalities.any((value) => value.toLowerCase() == modality);
  bool _hasOutput(String modality) =>
      outputModalities.any((value) => value.toLowerCase() == modality);

  bool supportsTask(AiModelTask task) {
    if (task == AiModelTask.textAnnotation && textCompletionVerified) {
      return true;
    }
    if (!capabilitiesKnown) {
      return false;
    }
    switch (task) {
      case AiModelTask.textAnnotation:
        return _hasInput('text') &&
            _hasOutput('text') &&
            (category == AiModelCategory.text ||
                category == AiModelCategory.multimodal);
      case AiModelTask.imageGeneration:
        return _hasOutput('image');
      case AiModelTask.videoGeneration:
        return _hasOutput('video');
      case AiModelTask.audioTranscription:
        return _hasInput('audio') && _hasOutput('text');
      case AiModelTask.embeddings:
        return _hasOutput('embedding') || category == AiModelCategory.embedding;
    }
  }

  bool get isKnownIncompatibleWithTextAnnotation =>
      capabilitiesKnown && !supportsTask(AiModelTask.textAnnotation);

  AiModelChoice copyWith({
    String? label,
    bool? isFreeTrial,
    int? contextLength,
    bool? isAvailableForInference,
    List<String>? inferenceProviders,
    AiModelCategory? category,
    List<String>? inputModalities,
    List<String>? outputModalities,
    bool? capabilitiesKnown,
    bool? textCompletionVerified,
  }) =>
      AiModelChoice(
        id: id,
        provider: provider,
        label: label ?? this.label,
        isFreeTrial: isFreeTrial ?? this.isFreeTrial,
        contextLength: contextLength ?? this.contextLength,
        isAvailableForInference:
            isAvailableForInference ?? this.isAvailableForInference,
        inferenceProviders: inferenceProviders ?? this.inferenceProviders,
        category: category ?? this.category,
        inputModalities: inputModalities ?? this.inputModalities,
        outputModalities: outputModalities ?? this.outputModalities,
        capabilitiesKnown: capabilitiesKnown ?? this.capabilitiesKnown,
        textCompletionVerified:
            textCompletionVerified ?? this.textCompletionVerified,
      );

  Map<String, dynamic> toStorageJson() => {
        'id': id,
        'provider': provider.name,
        'label': label,
        'isFreeTrial': isFreeTrial,
        'contextLength': contextLength,
        'isAvailableForInference': isAvailableForInference,
        'inferenceProviders': inferenceProviders,
        'category': category.name,
        'inputModalities': inputModalities,
        'outputModalities': outputModalities,
        'capabilitiesKnown': capabilitiesKnown,
        'textCompletionVerified': textCompletionVerified,
      };

  factory AiModelChoice.fromStorageJson(Map<String, dynamic> json) {
    final providerName = json['provider'];
    if (providerName is! String) {
      throw const FormatException('Stored model has no provider.');
    }
    final provider = AiProviderId.values.firstWhere(
      (item) => item.name == providerName,
      orElse: () => throw const FormatException('Stored model provider is invalid.'),
    );
    final categoryName = json['category'];
    final category = categoryName is String
        ? AiModelCategory.values.firstWhere(
            (item) => item.name == categoryName,
            orElse: () => AiModelCategory.unknown,
          )
        : AiModelCategory.unknown;
    final id = json['id'];
    if (id is! String || id.trim().isEmpty || id.length > 512) {
      throw const FormatException('Stored model ID is invalid.');
    }
    List<String> modalities(Object? value) => value is List
        ? value.whereType<String>().map((item) => item.toLowerCase()).take(16).toList()
        : const <String>[];
    return AiModelChoice(
      id: id.trim(),
      provider: provider,
      label: json['label'] is String ? json['label'] as String : null,
      isFreeTrial: json['isFreeTrial'] is bool ? json['isFreeTrial'] as bool : null,
      contextLength: json['contextLength'] is num
          ? (json['contextLength'] as num).toInt()
          : null,
      isAvailableForInference: json['isAvailableForInference'] is bool
          ? json['isAvailableForInference'] as bool
          : null,
      inferenceProviders: modalities(json['inferenceProviders']),
      category: category,
      inputModalities: modalities(json['inputModalities']),
      outputModalities: modalities(json['outputModalities']),
      capabilitiesKnown: json['capabilitiesKnown'] == true,
      textCompletionVerified: json['textCompletionVerified'] == true,
    );
  }

  factory AiModelChoice.fromJson(
    Map<String, dynamic> json,
    AiProviderId provider,
  ) {
    final rawId = json['id'];
    if (rawId is! String || rawId.trim().isEmpty) {
      throw const FormatException('Model entry has no valid id.');
    }
    final providerEntries = json['providers'] is List
        ? json['providers'] as List
        : const <Object?>[];
    final freeTrial = providerEntries.any(
      (item) => item is Map<Object?, Object?> && item['is_free'] == true,
    );
    final liveProviders = providerEntries
        .whereType<Map<Object?, Object?>>()
        .where((item) => item['status'] == 'live')
        .map((item) => item['provider'])
        .whereType<String>()
        .toList(growable: false);
    final contextLength = providerEntries
        .whereType<Map<Object?, Object?>>()
        .map((item) => item['context_length'])
        .whereType<num>()
        .fold<int?>(null, (best, value) {
      final next = value.toInt();
      return best == null || next > best ? next : best;
    });

    final rawModalities = json['modalities'];
    final rawInputs = json['inputModalities'] ??
        json['input_modalities'] ??
        (rawModalities is Map<Object?, Object?> ? rawModalities['input'] : null);
    final rawOutputs = json['outputModalities'] ??
        json['output_modalities'] ??
        (rawModalities is Map<Object?, Object?> ? rawModalities['output'] : null);
    List<String> normalize(Object? raw) => raw is List
        ? raw.whereType<String>()
            .map((value) => value.toLowerCase().trim())
            .where((value) => value.isNotEmpty)
            .take(16)
            .toList(growable: false)
        : const <String>[];
    var input = normalize(rawInputs);
    var output = normalize(rawOutputs);
    var known = input.isNotEmpty && output.isNotEmpty;

    final methods = json['supportedGenerationMethods'];
    if (!known && methods is List &&
        (methods.contains('generateContent') || methods.contains('interactions'))) {
      input = const ['text'];
      output = const ['text'];
      known = true;
    }
    if (!known) {
      for (final item in providerEntries.whereType<Map<Object?, Object?>>()) {
        if (item['task'] == 'conversational') {
          input = const ['text'];
          output = const ['text'];
          known = true;
          break;
        }
      }
    }

    return AiModelChoice(
      id: rawId.trim(),
      provider: provider,
      label: json['name'] is String
          ? json['name'] as String
          : json['displayName'] is String
              ? json['displayName'] as String
              : null,
      isFreeTrial: freeTrial || json['is_free'] == true,
      contextLength: contextLength ??
          (json['context_length'] as num?)?.toInt() ??
          (json['inputTokenLimit'] as num?)?.toInt(),
      isAvailableForInference: provider == AiProviderId.huggingFace
          ? providerEntries.isEmpty
              ? null
              : liveProviders.isNotEmpty
          : null,
      inferenceProviders: liveProviders,
      category: known ? _classifyModelCategory(input, output) : AiModelCategory.unknown,
      inputModalities: input,
      outputModalities: output,
      capabilitiesKnown: known,
    );
  }

  factory AiModelChoice.fromPublicCatalog(
    String id,
    Map<String, dynamic> json,
    AiProviderId provider,
  ) {
    final rawModalities = json['modalities'];
    final input = rawModalities is Map<Object?, Object?> && rawModalities['input'] is List
        ? (rawModalities['input'] as List).whereType<String>()
            .map((value) => value.toLowerCase().trim())
            .where((value) => value.isNotEmpty)
            .take(16)
            .toList(growable: false)
        : const <String>[];
    final output = rawModalities is Map<Object?, Object?> && rawModalities['output'] is List
        ? (rawModalities['output'] as List).whereType<String>()
            .map((value) => value.toLowerCase().trim())
            .where((value) => value.isNotEmpty)
            .take(16)
            .toList(growable: false)
        : const <String>[];
    final known = input.isNotEmpty && output.isNotEmpty;
    return AiModelChoice(
      id: id,
      provider: provider,
      label: json['name'] as String? ?? id,
      contextLength: (json['limit'] is Map<Object?, Object?>
              ? (json['limit'] as Map<Object?, Object?>)['context']
              : null) is num
          ? ((json['limit'] as Map<Object?, Object?>)['context'] as num).toInt()
          : null,
      category: known ? _classifyModelCategory(input, output) : AiModelCategory.unknown,
      inputModalities: input,
      outputModalities: output,
      capabilitiesKnown: known,
    );
  }
}

AiModelCategory _classifyModelCategory(
  List<String> input,
  List<String> output,
) {
  if (output.contains('video')) {
    return AiModelCategory.video;
  }
  if (output.contains('image')) {
    return AiModelCategory.image;
  }
  if (output.contains('audio') || (input.contains('audio') && output.contains('text'))) {
    return AiModelCategory.audio;
  }
  if (output.contains('embedding')) {
    return AiModelCategory.embedding;
  }
  if (output.contains('text') &&
      (input.any((value) => value != 'text') ||
          output.any((value) => value != 'text'))) {
    return AiModelCategory.multimodal;
  }
  if (input.contains('text') && output.contains('text')) {
    return AiModelCategory.text;
  }
  return AiModelCategory.other;
}

class AiProviderDefinition {
  const AiProviderDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.defaultBaseUrl,
    required this.keyLabel,
    required this.apiKind,
    this.keyRequired = true,
    this.fixedEndpoint = false,
    this.keyCreationUrl,
  });

  final AiProviderId id;
  final String name;
  final String description;
  final String defaultBaseUrl;
  final String keyLabel;
  final AiApiKind apiKind;
  final bool keyRequired;
  final bool fixedEndpoint;
  final String? keyCreationUrl;
}

class AiProviderCatalog {
  static const providers = <AiProviderDefinition>[
    AiProviderDefinition(
      id: AiProviderId.openAi,
      name: 'OpenAI',
      description:
          'يجلب النماذج المتاحة لمفتاحك ويستخدم واجهة Chat Completions.',
      defaultBaseUrl: 'https://api.openai.com/v1/',
      keyLabel: 'OpenAI API key',
      apiKind: AiApiKind.openAiChat,
      fixedEndpoint: true,
      keyCreationUrl: 'https://platform.openai.com/api-keys',
    ),
    AiProviderDefinition(
      id: AiProviderId.gemini,
      name: 'Google Gemini',
      description:
          'قائمة Gemini الرسمية مع Interactions API وتجربة GenerateContent التوافقية.',
      defaultBaseUrl:
          'https://generativelanguage.googleapis.com/v1beta/',
      keyLabel: 'Gemini API key',
      apiKind: AiApiKind.geminiInteractions,
      fixedEndpoint: true,
      keyCreationUrl: 'https://aistudio.google.com/app/apikey',
    ),
    AiProviderDefinition(
      id: AiProviderId.huggingFace,
      name: 'Hugging Face Inference Providers',
      description:
          'قائمة النماذج المتاحة عبر Router وبيانات التجربة المجانية حين توفرها المنصة.',
      defaultBaseUrl: 'https://router.huggingface.co/v1/',
      keyLabel: 'Hugging Face token',
      apiKind: AiApiKind.openAiChat,
      fixedEndpoint: true,
      keyCreationUrl: 'https://huggingface.co/settings/tokens',
    ),
    AiProviderDefinition(
      id: AiProviderId.compatible,
      name: 'OpenAI-compatible endpoint',
      description:
          'أي مزوّد يوفر /models و/chat/completions بالتنسيق المتوافق.',
      defaultBaseUrl: '',
      keyLabel: 'API key (يمكن تركه فارغاً للخوادم المحلية)',
      apiKind: AiApiKind.openAiChat,
      keyRequired: false,
    ),
  ];

  static AiProviderDefinition byId(AiProviderId id) =>
      providers.firstWhere((provider) => provider.id == id);
}

abstract interface class AiSecretStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterAiSecretStorage implements AiSecretStorage {
  FlutterAiSecretStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class AiCredentialStore {
  AiCredentialStore({AiSecretStorage? storage})
      : _storage = storage ?? FlutterAiSecretStorage();

  final AiSecretStorage _storage;

  String _key(AiProviderId provider) => 'ai.provider.${provider.name}.key';
  String _base(AiProviderId provider) => 'ai.provider.${provider.name}.base';
  String _model(AiProviderId provider) => 'ai.provider.${provider.name}.model';

  static const _executionModeKey = 'ai.execution.mode';
  static const _activeProviderKey = 'ai.execution.provider';
  static const _cloudConsentKey = 'ai.execution.cloud_consent';
  static const _deepgramKeyKey = 'speech.deepgram.api_key';
  static const _deepgramModelKey = 'speech.deepgram.model';
  static const _audioCloudConsentKey = 'speech.cloud_audio_consent';

  static const _taskToolOptions = <String, Set<String>>{
    'transcription': {'auto', 'whisper', 'deepgram'},
    'annotation': {'auto', 'qwen', 'cloud'},
  };

  Future<void> saveApiKey(AiProviderId provider, String apiKey) async {
    final normalized = apiKey.trim();
    if (normalized.isEmpty) {
      throw const FormatException('API key is empty.');
    }
    if (normalized.length > 4096 ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(normalized)) {
      throw const FormatException('API key has an invalid format.');
    }
    await _storage.write(_key(provider), normalized);
  }

  Future<String?> readApiKey(AiProviderId provider) =>
      _storage.read(_key(provider));

  Future<bool> hasApiKey(AiProviderId provider) async =>
      (await readApiKey(provider))?.isNotEmpty ?? false;

  Future<void> deleteApiKey(AiProviderId provider) =>
      _storage.delete(_key(provider));

  Future<void> saveBaseUrl(AiProviderId provider, String baseUrl) async {
    final normalized = baseUrl.trim();
    if (normalized.isNotEmpty) {
      _validateBaseUrl(normalized);
    }
    await _storage.write(_base(provider), normalized);
  }

  Future<String?> readBaseUrl(AiProviderId provider) =>
      _storage.read(_base(provider));

  Future<void> saveSelectedModel(
    AiProviderId provider,
    String modelId,
  ) async {
    final normalized = modelId.trim();
    if (normalized.isEmpty ||
        normalized.length > 512 ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(normalized)) {
      throw const FormatException('Model ID is invalid.');
    }
    await _storage.write(_model(provider), normalized);
  }

  Future<String?> readSelectedModel(AiProviderId provider) =>
      _storage.read(_model(provider));

  Future<void> deleteSelectedModel(AiProviderId provider) =>
      _storage.delete(_model(provider));

  Future<void> saveTaskTool(String task, String tool) async {
    final allowed = _taskToolOptions[task];
    if (allowed == null || !allowed.contains(tool)) {
      throw const FormatException('Task tool selection is invalid.');
    }
    await _storage.write('ai.task.$task.tool', tool);
  }

  Future<String> readTaskTool(String task) async {
    final allowed = _taskToolOptions[task];
    if (allowed == null) {
      throw const FormatException('Task is invalid.');
    }
    final saved = await _storage.read('ai.task.$task.tool') ?? 'auto';
    return allowed.contains(saved) ? saved : 'auto';
  }

  Future<void> saveDeepgramApiKey(String apiKey) async {
    final normalized = apiKey.trim();
    if (normalized.isEmpty ||
        normalized.length > 4096 ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(normalized)) {
      throw const FormatException('Deepgram API token is invalid.');
    }
    await _storage.write(_deepgramKeyKey, normalized);
  }

  Future<String?> readDeepgramApiKey() => _storage.read(_deepgramKeyKey);

  Future<bool> hasDeepgramApiKey() async =>
      (await readDeepgramApiKey())?.isNotEmpty ?? false;

  Future<void> deleteDeepgramApiKey() => _storage.delete(_deepgramKeyKey);

  Future<void> saveDeepgramModel(String modelId) async {
    final normalized = modelId.trim();
    if (normalized.isEmpty ||
        normalized.length > 128 ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(normalized)) {
      throw const FormatException('Deepgram model ID is invalid.');
    }
    await _storage.write(_deepgramModelKey, normalized);
  }

  Future<String> readDeepgramModel() async =>
      await _storage.read(_deepgramModelKey) ?? 'nova-3';

  Future<void> saveAudioCloudConsent(bool enabled) =>
      _storage.write(_audioCloudConsentKey, enabled ? 'true' : 'false');

  Future<bool> hasAudioCloudConsent() async =>
      await _storage.read(_audioCloudConsentKey) == 'true';

  Future<void> saveExecutionMode(String mode) async {
    if (mode != 'local' && mode != 'remote') {
      throw const FormatException('Execution mode must be local or remote.');
    }
    if (mode == 'remote' && !await hasCloudConsent()) {
      throw StateError('Cloud execution requires explicit persisted consent.');
    }
    await _storage.write(_executionModeKey, mode);
  }

  Future<String> readExecutionMode() async {
    final saved = await _storage.read(_executionModeKey) ?? 'local';
    if (saved != 'remote' && saved != 'local') {
      await _storage.write(_executionModeKey, 'local');
      return 'local';
    }
    if (saved == 'remote' && !await hasCloudConsent()) {
      await _storage.write(_executionModeKey, 'local');
      return 'local';
    }
    return saved;
  }

  Future<void> saveActiveProvider(AiProviderId provider) =>
      _storage.write(_activeProviderKey, provider.name);

  Future<AiProviderId> readActiveProvider() async {
    final value = await _storage.read(_activeProviderKey);
    return AiProviderId.values.firstWhere(
      (provider) => provider.name == value,
      orElse: () => AiProviderId.openAi,
    );
  }

  Future<void> saveCloudConsent(bool enabled) =>
      _storage.write(_cloudConsentKey, enabled ? 'true' : 'false');

  Future<bool> hasCloudConsent() async =>
      await _storage.read(_cloudConsentKey) == 'true';

  Future<void> requireCloudConsent() async {
    if (!await hasCloudConsent()) {
      throw StateError('Cloud provider requests require explicit consent.');
    }
  }

  static Uri _validateBaseUrl(String value) {
    final uri = Uri.tryParse(value);
    final secureRemote = uri?.scheme == 'https';
    final localEmulator = uri?.scheme == 'http' &&
        const {'10.0.2.2', '127.0.0.1', 'localhost'}.contains(uri?.host);
    if (uri == null ||
        !uri.hasAuthority ||
        !(secureRemote || localEmulator) ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException(
        'استخدم HTTPS للمضيف الخارجي، أو عنوان loopback محلياً لاختبار الخادم.',
      );
    }
    return uri;
  }
}

enum AiProviderFailureKind {
  authentication,
  permissionDenied,
  modelNotFound,
  rateLimited,
  quotaExceeded,
  invalidRequest,
  serviceUnavailable,
  unknown,
}

class AiProviderRequestException implements Exception {
  const AiProviderRequestException({
    required this.provider,
    required this.statusCode,
    this.code,
    this.retryAfter,
  });

  final AiProviderId provider;
  final int statusCode;

  /// A short, sanitized provider error identifier. Response bodies are never
  /// included because providers may echo prompt or credential material.
  final String? code;
  final Duration? retryAfter;

  AiProviderFailureKind get failureKind {
    final normalizedCode = (code ?? '').toLowerCase();
    if (statusCode == 401) return AiProviderFailureKind.authentication;
    if (statusCode == 403) return AiProviderFailureKind.permissionDenied;
    if (statusCode == 404) return AiProviderFailureKind.modelNotFound;
    if (statusCode == 429 &&
        (normalizedCode.contains('quota') ||
            normalizedCode.contains('resource_exhausted') ||
            normalizedCode.contains('billing'))) {
      return AiProviderFailureKind.quotaExceeded;
    }
    if (statusCode == 429) return AiProviderFailureKind.rateLimited;
    if (statusCode == 400 || statusCode == 422) {
      return AiProviderFailureKind.invalidRequest;
    }
    if (statusCode >= 500) return AiProviderFailureKind.serviceUnavailable;
    return AiProviderFailureKind.unknown;
  }

  /// Whether a response is transient. This does not mean every request is
  /// automatically retried: automatic retries are restricted to GET requests.
  bool get isRetryable =>
      statusCode == 429 ||
      statusCode == 500 ||
      statusCode == 502 ||
      statusCode == 503 ||
      statusCode == 504;

  String get userMessage {
    switch (failureKind) {
      case AiProviderFailureKind.authentication:
        return switch (provider) {
          AiProviderId.openAi =>
            'رفض OpenAI بيانات الاعتماد. تحقق من مفتاح API وصلاحيات المشروع.',
          AiProviderId.gemini =>
            'رفض Gemini مفتاح API أو إعدادات المشروع. تحقق من المفتاح وإمكانية استخدام الواجهة.',
          AiProviderId.huggingFace =>
            'رفض Hugging Face الرمز. تحقق من صلاحيات الرمز وإمكانية الوصول إلى النموذج.',
          AiProviderId.compatible =>
            'رفض الخادم بيانات الاعتماد. تحقق من مفتاح API وإعدادات المصادقة.',
        };
      case AiProviderFailureKind.permissionDenied:
        return switch (provider) {
          AiProviderId.openAi =>
            'لا يملك مفتاح OpenAI صلاحية هذا النموذج أو المشروع.',
          AiProviderId.gemini =>
            'لا تسمح إعدادات مشروع Google باستخدام هذا النموذج أو الواجهة.',
          AiProviderId.huggingFace =>
            'لا يملك رمز Hugging Face صلاحية مستودع النموذج أو مزوّد الاستدلال.',
          AiProviderId.compatible =>
            'رفض الخادم الصلاحية المطلوبة لهذا النموذج أو المسار.',
        };
      case AiProviderFailureKind.modelNotFound:
        return provider == AiProviderId.huggingFace
            ? 'تعذّر العثور على مستودع بهذا المعرّف في Hugging Face Hub. تحقق من صيغة owner/model ومن صلاحية الوصول.'
            : 'لم يعثر المزوّد على هذا النموذج ضمن النماذج المتاحة لحسابك.';
      case AiProviderFailureKind.rateLimited:
        return retryAfter != null && retryAfter! > Duration.zero
            ? 'فرض المزوّد مهلة بين الطلبات. انتظر قليلاً قبل إعادة المحاولة.'
            : 'تجاوزت حدّ الطلبات لدى المزوّد. انتظر قليلاً ثم أعد المحاولة.';
      case AiProviderFailureKind.quotaExceeded:
        return 'انتهت الحصة أو حدود الاستخدام لدى المزوّد. تحقق من الرصيد والحدود قبل إعادة المحاولة.';
      case AiProviderFailureKind.invalidRequest:
        return 'رفض المزوّد صيغة الطلب أو إعداداته. تحقق من النموذج والطلب المحدد.';
      case AiProviderFailureKind.serviceUnavailable:
        return 'خدمة المزوّد غير متاحة مؤقتاً. حاول مجدداً بعد قليل.';
      case AiProviderFailureKind.unknown:
        return 'تعذّر إكمال الطلب لدى المزوّد. تحقق من إعداداته ثم أعد المحاولة.';
    }
  }

  @override
  String toString() =>
      'AI provider request failed: ${failureKind.name} (HTTP $statusCode).';
}

class AiModelGateway {
  AiModelGateway({
    AiCredentialStore? credentials,
    http.Client? client,
  })  : credentials = credentials ?? AiCredentialStore(),
        _client = client ?? http.Client();

  final AiCredentialStore credentials;
  final http.Client _client;

  Future<void> _requireConsentForEndpoint(
    AiProviderId provider,
    Uri base,
  ) async {
    const localHosts = {'10.0.2.2', '127.0.0.1', 'localhost'};
    final localCompatible = provider == AiProviderId.compatible &&
        localHosts.contains(base.host);
    if (!localCompatible) {
      await credentials.requireCloudConsent();
    }
  }

  Future<List<AiModelChoice>> listModels(
    AiProviderId provider, {
    String? apiKeyOverride,
    String? baseUrlOverride,
  }) async {
    final definition = AiProviderCatalog.byId(provider);
    final key = apiKeyOverride ?? await credentials.readApiKey(provider);
    if (definition.keyRequired && (key == null || key.isEmpty)) {
      return _listPublicCatalogModels(provider);
    }
    final base = await _resolveBase(provider, baseUrlOverride);
    await _requireConsentForEndpoint(provider, base);
    final uri = provider == AiProviderId.gemini
        ? _geminiModelsUri(base)
        : _openAiModelsUri(base);
    final response = await _getWithRetry(
      uri,
      provider: provider,
      headers: _headers(provider, key),
      timeout: const Duration(seconds: 25),
    );
    final decoded = _decodeResponse(response, provider);
    final rawModels = provider == AiProviderId.gemini
        ? decoded['models']
        : decoded['data'];
    if (rawModels is! List) {
      throw const FormatException(
        'Provider response did not contain a model list.',
      );
    }

    final result = <AiModelChoice>[];
    for (final raw in rawModels) {
      if (raw is! Map<String, dynamic>) {
        continue;
      }
      Map<String, dynamic> modelJson = raw;
      if (provider == AiProviderId.gemini) {
        final name = raw['name'];
        if (name is! String || name.isEmpty) {
          continue;
        }
        modelJson = {
          'id': name.replaceFirst('models/', ''),
          'name': raw['displayName'] ?? name,
          'supportedGenerationMethods': raw['supportedGenerationMethods'],
          'modalities': raw['modalities'],
          'input_modalities': raw['input_modalities'],
          'output_modalities': raw['output_modalities'],
        };
        final methods = raw['supportedGenerationMethods'];
        if (methods is List &&
            !methods.contains('generateContent') &&
            !methods.contains('interactions')) {
          continue;
        }
      }
      try {
        result.add(AiModelChoice.fromJson(modelJson, provider));
      } on FormatException {
        continue;
      }
    }
    result.sort((a, b) => a.id.compareTo(b.id));
    if (result.isEmpty) {
      throw const FormatException('لم يُرجع المزوّد نماذج قابلة للاستخدام.');
    }
    return result;
  }

  /// Public model discovery is deliberately independent from API credentials.
  /// Models.dev publishes provider/model metadata without exposing account secrets.
  Future<List<AiModelChoice>> _listPublicCatalogModels(
    AiProviderId provider,
  ) async {
    const providerKeys = {
      AiProviderId.openAi: 'openai',
      AiProviderId.gemini: 'google',
      AiProviderId.huggingFace: 'huggingface',
    };
    final providerKey = providerKeys[provider];
    if (providerKey == null) {
      throw StateError(
        'أدخل عنوان الخادم المحلي أو المتوافق قبل اكتشاف نماذجه.',
      );
    }
    final response = await _getWithRetry(
      Uri.https('models.dev', '/api.json'),
      provider: provider,
      timeout: const Duration(seconds: 30),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _providerException(response, provider);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('كتالوج النماذج العام غير صالح.');
    }
    final providerData = decoded[providerKey];
    if (providerData is! Map<Object?, Object?> || providerData['models'] is! Map<Object?, Object?>) {
      throw const FormatException('لم يعثر الكتالوج العام على المزوّد المطلوب.');
    }
    final models = <AiModelChoice>[];
    for (final entry in (providerData['models'] as Map<Object?, Object?>).entries) {
      if (entry.key is! String || entry.value is! Map<Object?, Object?>) {
        continue;
      }
      try {
        models.add(AiModelChoice.fromPublicCatalog(
          entry.key as String,
          Map<String, dynamic>.from(entry.value as Map<Object?, Object?>),
          provider,
        ));
      } on FormatException {
        continue;
      }
    }
    models.sort((a, b) => a.displayName.compareTo(b.displayName));
    if (models.isEmpty) {
      throw const FormatException('لا توجد نماذج منشورة لهذا المزوّد في الكتالوج العام.');
    }
    return models;
  }

  /// Resolves an exact provider model ID without depending on the full catalog
  /// endpoint. The caller should still send a test completion before use.
  Future<AiModelChoice> findModelById(
    AiProviderId provider, {
    required String modelId,
    String? baseUrlOverride,
  }) async {
    final id = modelId.trim();
    if (id.isEmpty ||
        id.length > 512 ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(id)) {
      throw const FormatException('Model ID is invalid.');
    }
    final definition = AiProviderCatalog.byId(provider);
    final key = await credentials.readApiKey(provider);
    if (definition.keyRequired && (key == null || key.isEmpty)) {
      final catalog = await _listPublicCatalogModels(provider);
      return catalog.firstWhere(
        (model) => model.id == id,
        orElse: () => throw StateError(
          'النموذج غير موجود في الكتالوج العام؛ أضف بيانات اعتماد المزوّد للتحقق من معرّف خاص بحسابك.',
        ),
      );
    }
    final base = await _resolveBase(provider, baseUrlOverride);
    await _requireConsentForEndpoint(provider, base);

    if (provider == AiProviderId.huggingFace) {
      return _findHuggingFaceModel(
        id,
        key: key,
        routerBase: base,
      );
    }

    final normalizedId = provider == AiProviderId.gemini
        ? id.replaceFirst(RegExp(r'^models/'), '')
        : id;
    if (normalizedId.isEmpty) {
      throw const FormatException('Model ID is invalid.');
    }
    final uri = base.resolve('models/${Uri.encodeComponent(normalizedId)}');
    final response = await _getWithRetry(
      uri,
      provider: provider,
      headers: _headers(provider, key),
      timeout: const Duration(seconds: 25),
    );
    final body = _decodeResponse(response, provider);
    final returnedId = provider == AiProviderId.gemini
        ? (body['name'] as String? ?? '').replaceFirst('models/', '')
        : body['id'] as String? ?? '';
    if (returnedId.isEmpty || returnedId != normalizedId) {
      throw const FormatException(
        'Provider returned a different model ID than requested.',
      );
    }

    if (provider == AiProviderId.gemini) {
      final methods = body['supportedGenerationMethods'];
      if (methods is! List ||
          (!methods.contains('generateContent') &&
              !methods.contains('interactions'))) {
        throw const FormatException(
          'وجدنا نموذج Gemini، لكنه لا يعلن دعم generateContent أو Interactions، لذلك لا يناسب مهام المحادثة في CUTAWAN.',
        );
      }
    }

    return AiModelChoice.fromJson({
      'id': returnedId,
      'name': body['displayName'] ?? body['baseModelId'] ?? body['name'],
      'is_free': body['is_free'],
      'context_length': body['context_length'],
      'inputTokenLimit': body['inputTokenLimit'],
      'supportedGenerationMethods': body['supportedGenerationMethods'],
      'modalities': body['modalities'],
      'input_modalities': body['input_modalities'],
      'output_modalities': body['output_modalities'],
    }, provider);
  }

  Future<AiModelChoice> _findHuggingFaceModel(
    String id, {
    required String? key,
    required Uri routerBase,
  }) async {
    final segments = id.split('/');
    if (segments.length != 2 ||
        segments.any((segment) =>
            segment.trim().isEmpty ||
            segment == '.' ||
            segment == '..' ||
            segment.contains('\\') ||
            segment.contains('?') ||
            segment.contains('#'))) {
      throw const FormatException(
        'اكتب معرّف Hugging Face كاملاً بصيغة owner/model.',
      );
    }
    final encodedId = segments.map(Uri.encodeComponent).join('/');
    final headers = _headers(AiProviderId.huggingFace, key);

    // First verify the canonical Hub repository. This distinguishes a real
    // model repository from a router/provider availability failure.
    final hubUri = Uri.https(
      'huggingface.co',
      '/api/models/${segments[0]}/${segments[1]}',
      {'expand': 'inferenceProviderMapping'},
    );
    final hubResponse = await _getWithRetry(
      hubUri,
      provider: AiProviderId.huggingFace,
      headers: headers,
      timeout: const Duration(seconds: 25),
    );
    final hub = _decodeResponse(hubResponse, AiProviderId.huggingFace);
    final hubId = hub['id'] as String? ?? hub['_id'] as String? ?? '';
    if (hubId != id) {
      throw const FormatException(
        'أعاد Hugging Face مستودعاً بمعرّف مختلف عن المعرّف المطلوب.',
      );
    }

    var mappedProviders = _hubConversationalProviders(
      hub['inferenceProviderMapping'],
    );

    // The model-specific expansion can be temporarily incomplete while the
    // provider-filtered catalog already lists the model. Cross-check the
    // current provider catalog before declaring the model unavailable.
    if (mappedProviders.isEmpty) {
      final catalogUri = Uri.https(
        'huggingface.co',
        '/api/models',
        {
          'inference_provider': 'all',
          'search': id,
          'expand': 'inferenceProviderMapping',
        },
      );
      try {
        final catalogResponse = await _getWithRetry(
          catalogUri,
          provider: AiProviderId.huggingFace,
          headers: headers,
          timeout: const Duration(seconds: 25),
        );
        if (catalogResponse.statusCode >= 200 &&
            catalogResponse.statusCode < 300) {
          final decoded = jsonDecode(catalogResponse.body);
          if (decoded is List) {
            for (final item in decoded.whereType<Map<String, dynamic>>()) {
              if (item['id'] == id) {
                mappedProviders = _hubConversationalProviders(
                  item['inferenceProviderMapping'],
                );
                break;
              }
            }
          }
        }
      } on TimeoutException {
        // The direct Router lookup below remains the final availability check.
      } on FormatException {
        // Never turn a catalog-format issue into a false "Hub model missing".
      }
    }

    final routerUri = routerBase.resolve('models/$encodedId');
    try {
      final routerResponse = await _getWithRetry(
        routerUri,
        provider: AiProviderId.huggingFace,
        headers: headers,
        timeout: const Duration(seconds: 25),
      );
      final router = _decodeResponse(routerResponse, AiProviderId.huggingFace);
      final routerId = router['id'] as String? ?? '';
      if (routerId.isNotEmpty && routerId != id) {
        throw const FormatException(
          'أعاد Hugging Face Router نموذجاً بمعرّف مختلف.',
        );
      }
      final choice = AiModelChoice.fromJson(
        <String, dynamic>{...router, 'id': id},
        AiProviderId.huggingFace,
      );
      final liveProviders = choice.inferenceProviders.isNotEmpty
          ? choice.inferenceProviders
          : mappedProviders;
      final hasConversationalProvider = liveProviders.isNotEmpty;
      return AiModelChoice(
        id: id,
        provider: AiProviderId.huggingFace,
        label: hub['id'] as String? ?? choice.label ?? id,
        isFreeTrial: choice.isFreeTrial,
        contextLength: choice.contextLength,
        isAvailableForInference: choice.isAvailableForInference ??
            mappedProviders.isNotEmpty,
        inferenceProviders: liveProviders,
        category: choice.capabilitiesKnown
            ? choice.category
            : hasConversationalProvider
                ? AiModelCategory.text
                : AiModelCategory.unknown,
        inputModalities: choice.capabilitiesKnown
            ? choice.inputModalities
            : hasConversationalProvider
                ? const ['text']
                : const [],
        outputModalities: choice.capabilitiesKnown
            ? choice.outputModalities
            : hasConversationalProvider
                ? const ['text']
                : const [],
        capabilitiesKnown: choice.capabilitiesKnown || hasConversationalProvider,
      );
    } on AiProviderRequestException catch (error) {
      if (error.statusCode != 404) {
        rethrow;
      }
      // Hub existence is still a valid discovery result. Keep it as a
      // candidate, but mark it as unavailable on the compatible Router.
      return AiModelChoice(
        id: id,
        provider: AiProviderId.huggingFace,
        label: id,
        isAvailableForInference: false,
        inferenceProviders: mappedProviders,
      );
    }
  }

  List<String> _hubConversationalProviders(Object? rawMapping) {
    if (rawMapping is! Map<Object?, Object?>) {
      return const [];
    }
    final providers = <String>[];
    for (final entry in rawMapping.entries) {
      final providerName = entry.key;
      final details = entry.value;
      if (providerName is! String ||
          details is! Map<Object?, Object?> ||
          details['status'] != 'live' ||
          details['task'] != 'conversational') {
        continue;
      }
      providers.add(providerName);
    }
    providers.sort();
    return providers;
  }

  Future<String> testModel(
    AiProviderId provider, {
    required String modelId,
    String? apiKeyOverride,
    String? baseUrlOverride,
  }) =>
      complete(
        provider,
        modelId: modelId,
        prompt: 'Reply with exactly: CUTAWAN connection successful.',
        apiKeyOverride: apiKeyOverride,
        baseUrlOverride: baseUrlOverride,
        maxTokens: 48,
      );

  Future<String> complete(
    AiProviderId provider, {
    required String modelId,
    required String prompt,
    String? apiKeyOverride,
    String? baseUrlOverride,
    int maxTokens = 900,
    AiModelTask? requiredTask,
    AiModelChoice? modelCapabilities,
  }) async {
    final normalizedModelId = modelId.trim();
    if (normalizedModelId.isEmpty ||
        normalizedModelId.length > 512 ||
        RegExp(r'[\x00-\x1F\x7F]').hasMatch(normalizedModelId)) {
      throw const FormatException('Model ID is invalid.');
    }
    if (prompt.trim().isEmpty ||
        prompt.length > 50000 ||
        maxTokens < 1 ||
        maxTokens > 4096) {
      throw const FormatException('AI prompt or output-token limit is invalid.');
    }
    if (requiredTask != null &&
        (modelCapabilities == null ||
            modelCapabilities.provider != provider ||
            modelCapabilities.id != normalizedModelId ||
            !modelCapabilities.supportsTask(requiredTask) ||
            (requiredTask == AiModelTask.textAnnotation &&
                !modelCapabilities.textCompletionVerified))) {
      throw StateError(
        'The selected model has no verified capability for ${requiredTask.name}.',
      );
    }
    final definition = AiProviderCatalog.byId(provider);
    final key = apiKeyOverride ?? await credentials.readApiKey(provider);
    if (definition.keyRequired && (key == null || key.isEmpty)) {
      throw StateError('احفظ مفتاح API لهذا المزوّد أولاً.');
    }
    final base = await _resolveBase(provider, baseUrlOverride);
    await _requireConsentForEndpoint(provider, base);
    if (provider == AiProviderId.gemini) {
      try {
        return await _completeGeminiInteractions(
          base,
          key,
          normalizedModelId,
          prompt,
        );
      } on AiProviderRequestException catch (error) {
        if (!_supportsLegacyGeminiFallback(error)) rethrow;
        return _completeGeminiGenerateContent(
          base,
          key,
          normalizedModelId,
          prompt,
          maxTokens,
        );
      }
    }
    final response = await _client
        .post(
          _openAiCompletionUri(base),
          headers: {
            ..._headers(provider, key),
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': normalizedModelId,
            'messages': [
              {'role': 'user', 'content': prompt},
            ],
            'max_tokens': maxTokens,
            'temperature': 0,
          }),
        )
        .timeout(const Duration(seconds: 90));
    return _extractOpenAiText(_decodeResponse(response, provider));
  }

  Future<String> _completeGeminiInteractions(
    Uri base,
    String? key,
    String model,
    String prompt,
  ) async {
    final response = await _client
        .post(
          _geminiInteractionsUri(base),
          headers: {
            ..._headers(AiProviderId.gemini, key),
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'model': model, 'input': prompt}),
        )
        .timeout(const Duration(seconds: 90));
    return _extractGeminiText(_decodeResponse(response, AiProviderId.gemini));
  }

  Future<String> _completeGeminiGenerateContent(
    Uri base,
    String? key,
    String model,
    String prompt,
    int maxTokens,
  ) async {
    final uri = base.resolve('models/${Uri.encodeComponent(model)}:generateContent');
    final response = await _client
        .post(
          uri,
          headers: {
            ..._headers(AiProviderId.gemini, key),
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'contents': [
              {
                'role': 'user',
                'parts': [{'text': prompt}],
              },
            ],
            'generationConfig': {
              'temperature': 0,
              'maxOutputTokens': maxTokens,
            },
          }),
        )
        .timeout(const Duration(seconds: 90));
    final decoded = _decodeResponse(response, provider);
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty ||
        candidates.first is! Map<String, dynamic>) {
      throw const FormatException(
        'Gemini GenerateContent response has no candidates.',
      );
    }
    final content = (candidates.first as Map<String, dynamic>)['content'];
    if (content is! Map<String, dynamic> || content['parts'] is! List<Object?>) {
      throw const FormatException('Gemini response did not contain text parts.');
    }
    final parts = (content['parts'] as List<Object?>)
        .whereType<Map<String, dynamic>>()
        .map((part) => part['text'])
        .whereType<String>()
        .toList(growable: false);
    if (parts.isEmpty) {
      throw const FormatException('Gemini response contained no text.');
    }
    return parts.join('\n');
  }

  bool _supportsLegacyGeminiFallback(AiProviderRequestException error) =>
      error.statusCode == 404 ||
      (error.statusCode == 400 &&
          const {'NOT_FOUND', 'INVALID_ARGUMENT', 'UNSUPPORTED'}.
              contains(error.code));

  Future<Uri> _resolveBase(
    AiProviderId provider,
    String? override,
  ) async {
    final definition = AiProviderCatalog.byId(provider);
    final saved = await credentials.readBaseUrl(provider);
    final base = (override ??
            saved ??
            definition.defaultBaseUrl)
        .trim();
    if (provider == AiProviderId.gemini) {
      final uri = AiCredentialStore._validateBaseUrl(base);
      if (uri.host != 'generativelanguage.googleapis.com' ||
          !(uri.path == '/v1beta' || uri.path.startsWith('/v1beta/'))) {
        throw const FormatException('Gemini base URL must use the Google API host.');
      }
      return _ensureTrailingSlash(uri);
    }
    final uri = AiCredentialStore._validateBaseUrl(base);
    if (provider == AiProviderId.openAi &&
        uri.host != 'api.openai.com') {
      throw const FormatException('OpenAI base URL host is fixed.');
    }
    if (provider == AiProviderId.huggingFace &&
        uri.host != 'router.huggingface.co') {
      throw const FormatException('Hugging Face base URL host is fixed.');
    }
    return _ensureTrailingSlash(uri);
  }

  Uri _ensureTrailingSlash(Uri uri) {
    final path = uri.path.endsWith('/') ? uri.path : '${uri.path}/';
    return uri.replace(path: path);
  }

  Uri _openAiModelsUri(Uri base) => base.resolve('models');
  Uri _openAiCompletionUri(Uri base) => base.resolve('chat/completions');
  Uri _geminiModelsUri(Uri base) => base.resolve('models');
  Uri _geminiInteractionsUri(Uri base) => base.resolve('interactions');

  Map<String, String> _headers(AiProviderId provider, String? key) => {
        'Accept': 'application/json',
        if (provider != AiProviderId.gemini &&
            key != null &&
            key.isNotEmpty)
          'Authorization': 'Bearer $key',
        if (provider == AiProviderId.gemini && key != null && key.isNotEmpty)
          'x-goog-api-key': key,
      };

  static const _maximumSafeGetRetries = 2;

  Future<http.Response> _getWithRetry(
    Uri uri, {
    required AiProviderId provider,
    Map<String, String>? headers,
    required Duration timeout,
  }) async {
    for (var attempt = 0; attempt <= _maximumSafeGetRetries; attempt++) {
      try {
        final response = await _client
            .get(uri, headers: headers)
            .timeout(timeout);
        final retryableStatus = response.statusCode == 429 ||
            response.statusCode == 500 ||
            response.statusCode == 502 ||
            response.statusCode == 503 ||
            response.statusCode == 504;
        if (!retryableStatus || attempt == _maximumSafeGetRetries) {
          return response;
        }
        final failure = _providerException(response, provider);
        await Future<void>.delayed(_safeGetRetryDelay(failure.retryAfter, attempt));
      } on TimeoutException {
        if (attempt == _maximumSafeGetRetries) rethrow;
        await Future<void>.delayed(_safeGetRetryDelay(null, attempt));
      } on http.ClientException {
        if (attempt == _maximumSafeGetRetries) rethrow;
        await Future<void>.delayed(_safeGetRetryDelay(null, attempt));
      }
    }
    throw StateError('Safe GET retry loop ended unexpectedly.');
  }

  Duration _safeGetRetryDelay(Duration? retryAfter, int attempt) {
    const maximumDelay = Duration(seconds: 2);
    if (retryAfter != null) {
      if (retryAfter <= Duration.zero) return Duration.zero;
      return retryAfter > maximumDelay ? maximumDelay : retryAfter;
    }
    return Duration(milliseconds: 250 * (1 << attempt));
  }

  AiProviderRequestException _providerException(
    http.Response response,
    AiProviderId provider,
  ) {
    String? code;
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        final error = body['error'];
        Object? rawCode;
        if (error is Map<String, dynamic>) {
          rawCode = error['code'];
          if (rawCode is! String) {
            rawCode = error['status'] ?? error['type'];
          }
        } else {
          rawCode = body['code'];
        }
        if (rawCode is String) {
          final normalized = rawCode.trim();
          if (normalized.length <= 64 &&
              RegExp(r'^[A-Za-z0-9_.-]+
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('AI provider returned invalid JSON.');
    }
    return decoded;
  }

  String _extractOpenAiText(Map<String, dynamic> body) {
    final choices = body['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map<String, dynamic>) {
      throw const FormatException('Chat completion returned no choices.');
    }
    final message = (choices.first as Map<String, dynamic>)['message'];
    if (message is! Map<String, dynamic>) {
      throw const FormatException('Chat completion returned no message.');
    }
    final content = message['content'];
    if (content is String) {
      return content;
    }
    if (content is List) {
      final parts = content
          .whereType<Map<String, dynamic>>()
          .map((part) => part['text'])
          .whereType<String>()
          .toList(growable: false);
      if (parts.isNotEmpty) {
        return parts.join('\n');
      }
    }
    throw const FormatException('Chat completion contained no text.');
  }

  String _extractGeminiText(Map<String, dynamic> body) {
    final output = body['output'];
    if (output is List) {
      final parts = output
          .whereType<Map<String, dynamic>>()
          .where((item) => item['type'] == 'text')
          .map((item) => item['text'])
          .whereType<String>()
          .toList(growable: false);
      if (parts.isNotEmpty) return parts.join('\n');
    }
    final outputText = body['output_text'];
    if (outputText is String && outputText.isNotEmpty) {
      return outputText;
    }
    throw const FormatException('Gemini Interactions response contained no text.');
  }

  void close() => _client.close();
}
).hasMatch(normalized)) {
            code = normalized.toUpperCase();
          }
        }
      }
    } on FormatException {
      // Never include raw response bodies in errors; they can echo secrets.
    }

    final rawRetryAfter = response.headers['retry-after']?.trim();
    final retrySeconds = rawRetryAfter == null
        ? null
        : int.tryParse(rawRetryAfter);
    final retryAfter = retrySeconds == null
        ? null
        : Duration(seconds: retrySeconds.clamp(0, 60).toInt());

    return AiProviderRequestException(
      provider: provider,
      statusCode: response.statusCode,
      code: code,
      retryAfter: retryAfter,
    );
  }

  Map<String, dynamic> _decodeResponse(
    http.Response response,
    AiProviderId provider,
  ) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _providerException(response, provider);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('AI provider returned invalid JSON.');
    }
    return decoded;
  }

  String _extractOpenAiText(Map<String, dynamic> body) {
    final choices = body['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map<String, dynamic>) {
      throw const FormatException('Chat completion returned no choices.');
    }
    final message = (choices.first as Map<String, dynamic>)['message'];
    if (message is! Map<String, dynamic>) {
      throw const FormatException('Chat completion returned no message.');
    }
    final content = message['content'];
    if (content is String) {
      return content;
    }
    if (content is List) {
      final parts = content
          .whereType<Map<String, dynamic>>()
          .map((part) => part['text'])
          .whereType<String>()
          .toList(growable: false);
      if (parts.isNotEmpty) {
        return parts.join('\n');
      }
    }
    throw const FormatException('Chat completion contained no text.');
  }

  String _extractGeminiText(Map<String, dynamic> body) {
    final output = body['output'];
    if (output is List) {
      final parts = output
          .whereType<Map<String, dynamic>>()
          .where((item) => item['type'] == 'text')
          .map((item) => item['text'])
          .whereType<String>()
          .toList(growable: false);
      if (parts.isNotEmpty) return parts.join('\n');
    }
    final outputText = body['output_text'];
    if (outputText is String && outputText.isNotEmpty) {
      return outputText;
    }
    throw const FormatException('Gemini Interactions response contained no text.');
  }

  void close() => _client.close();
}
