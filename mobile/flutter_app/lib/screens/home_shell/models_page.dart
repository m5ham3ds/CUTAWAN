import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import 'package:whisper_cpp_flutter_plus/whisper_cpp_flutter_plus.dart';

import '../../services/ai_model_gateway.dart';
import '../../services/deepgram_transcription_service.dart';
import '../../services/android_video_picker.dart';
import '../../services/qwen_model_manager.dart';
import 'shared_ui_primitives.dart';

class ModelsPage extends StatefulWidget {
  const ModelsPage({
    super.key,
    this.whisperManager,
    this.qwenManager,
    this.credentials,
    this.gateway,
    this.checkWhisperInstalled,
    this.checkQwenInstalled,
  });

  final WhisperModelManager? whisperManager;
  final QwenModelManager? qwenManager;
  final AiCredentialStore? credentials;
  final AiModelGateway? gateway;
  final Future<bool> Function()? checkWhisperInstalled;
  final Future<bool> Function()? checkQwenInstalled;

  @override
  State<ModelsPage> createState() => _ModelsPageState();
}

class _ModelsPageState extends State<ModelsPage> {
  late final WhisperModelManager _whisper =
      widget.whisperManager ?? WhisperModelManager();
  late final QwenModelManager _qwen =
      widget.qwenManager ?? QwenModelManager();
  late final AiCredentialStore _credentials =
      widget.credentials ?? AiCredentialStore();
  late final AiModelGateway _gateway =
      widget.gateway ?? AiModelGateway(credentials: _credentials);

  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _baseUrlController = TextEditingController();
  final TextEditingController _modelIdController = TextEditingController();
  final TextEditingController _deepgramKeyController = TextEditingController();
  final TextEditingController _deepgramModelController =
      TextEditingController(text: 'nova-3');

  AiProviderId _provider = AiProviderId.openAi;
  List<AiModelChoice> _remoteModels = [];
  String? _selectedRemoteModel;
  String _executionMode = 'local';
  String? _providerMessage;
  String? _providerError;
  String? _deepgramMessage;
  String? _deepgramError;
  String? _error;
  bool _loading = true;
  bool _busy = false;
  bool _remoteBusy = false;
  bool _findingModel = false;
  bool _whisperInstalled = false;
  bool _qwenInstalled = false;
  bool _keySaved = false;
  bool _cloudConsent = false;
  String _transcriptionTool = 'auto';
  String _annotationTool = 'auto';
  bool _deepgramKeySaved = false;
  bool _audioCloudConsent = false;
  List<DeepgramModelChoice> _deepgramModels = [];
  double? _progress;

  @override
  void initState() {
    super.initState();
    _refreshModels();
    _loadProviderPreferences();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelIdController.dispose();
    _deepgramKeyController.dispose();
    _deepgramModelController.dispose();
    _whisper.close();
    _gateway.close();
    super.dispose();
  }

  Future<void> _loadProviderPreferences() async {
    final provider = _provider;
    final definition = AiProviderCatalog.byId(provider);
    final values = await Future.wait<Object?>([
      _credentials.hasApiKey(provider),
      _credentials.readBaseUrl(provider),
      _credentials.readSelectedModel(provider),
      _credentials.readExecutionMode(),
      _credentials.hasCloudConsent(),
      _credentials.readTaskTool('transcription'),
      _credentials.readTaskTool('annotation'),
      _credentials.hasDeepgramApiKey(),
      _credentials.readDeepgramModel(),
      _credentials.hasAudioCloudConsent(),
    ]);
    if (!mounted) {
      return;
    }
    setState(() {
      _keySaved = values[0] as bool;
      final savedBase = values[1] as String?;
      _baseUrlController.text =
          savedBase?.isNotEmpty == true ? savedBase! : definition.defaultBaseUrl;
      _selectedRemoteModel = values[2] as String?;
      _modelIdController.text = _selectedRemoteModel ?? '';
      _executionMode = values[3] as String? ?? 'local';
      _cloudConsent = values[4] as bool? ?? false;
      _transcriptionTool = values[5] as String? ?? 'auto';
      _annotationTool = values[6] as String? ?? 'auto';
      _deepgramKeySaved = values[7] as bool? ?? false;
      _deepgramModelController.text = values[8] as String? ?? 'nova-3';
      _audioCloudConsent = values[9] as bool? ?? false;
    });
  }

  Future<void> _selectProvider(AiProviderId? provider) async {
    if (provider == null || _remoteBusy) {
      return;
    }
    setState(() {
      _provider = provider;
      _remoteModels = [];
      _selectedRemoteModel = null;
      _providerMessage = null;
      _providerError = null;
      _error = null;
      _apiKeyController.clear();
    });
    await _loadProviderPreferences();
  }

  Future<void> _refreshModels() async {
    try {
      final whisperInstalled = widget.checkWhisperInstalled != null
          ? await widget.checkWhisperInstalled!()
          : await _whisper.findCatalogModel(WhisperModelCatalog.base) != null;
      final qwenInstalled = widget.checkQwenInstalled != null
          ? await widget.checkQwenInstalled!()
          : await _qwen.findInstalled() != null;
      if (!mounted) {
      return;
    }
      setState(() {
        _whisperInstalled = whisperInstalled;
        _qwenInstalled = qwenInstalled;
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = 'تعذّر التحقق من سلامة أحد النماذج المحلية: $error';
          _loading = false;
        });
      }
    }
  }

  Future<bool> _hasFreeSpace(int requiredBytes) async {
    final available = await AndroidVideoPicker.availableStorageBytes();
    if (available >= requiredBytes) {
      return true;
    }
    if (mounted) {
      setState(() => _error =
          'المساحة الحرة غير كافية. المطلوب نحو ${formatCutawanBytes(requiredBytes)}، والمتاح ${formatCutawanBytes(available)}.');
    }
    return false;
  }

  Future<void> _downloadWhisper() async {
    if (_busy) {
      return;
    }
    final required = WhisperModelCatalog.base.approximateBytes +
        96 * 1024 * 1024;
    if (!await _hasFreeSpace(required)) {
      return;
    }
    setState(() {
      _busy = true;
      _progress = 0;
      _error = null;
    });
    try {
      await for (final update
          in _whisper.downloadCatalogModel(WhisperModelCatalog.base)) {
        if (mounted) {
          setState(() => _progress = update.fraction);
        }
      }
      await _refreshModels();
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'فشل تنزيل/التحقق من Whisper: $error');
      }
    } finally {
      if (mounted) {
        setState(() { _busy = false; _progress = null; });
      }
    }
  }

  Future<void> _downloadQwen() async {
    if (_busy) {
      return;
    }
    if (!await _hasFreeSpace(QwenModelManager.minimumFreeBytes)) {
      return;
    }
    setState(() {
      _busy = true;
      _progress = 0;
      _error = null;
    });
    try {
      await _qwen.download(onProgress: (update) {
        if (mounted) {
          setState(() => _progress = update.fraction);
        }
      });
      await _refreshModels();
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'فشل تنزيل/التحقق من Qwen: $error');
      }
    } finally {
      if (mounted) {
        setState(() { _busy = false; _progress = null; });
      }
    }
  }

  Future<void> _deleteWhisper() async {
    if (_busy) {
      return;
    }
    try {
      final model = await _whisper.find(WhisperModelCatalog.base.fileName);
      if (model != null) {
        await model.delete();
      }
      if (mounted) {
        setState(() => _whisperInstalled = false);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'تعذّر حذف نموذج Whisper: $error');
      }
    }
  }

  Future<void> _deleteQwen() async {
    if (_busy) {
      return;
    }
    try {
      await _qwen.deleteInstalled();
      if (mounted) {
        setState(() => _qwenInstalled = false);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'تعذّر حذف نموذج Qwen: $error');
      }
    }
  }

  Future<void> _saveRemoteSettings() async {
    if (_remoteBusy) {
      return;
    }
    final definition = AiProviderCatalog.byId(_provider);
    setState(() {
      _remoteBusy = true;
      _providerMessage = null;
      _providerError = null;
    });
    try {
      final baseUrl = _baseUrlController.text.trim();
      if (!definition.fixedEndpoint) {
        await _credentials.saveBaseUrl(_provider, baseUrl);
      }
      final key = _apiKeyController.text.trim();
      if (key.isNotEmpty) {
        await _credentials.saveApiKey(_provider, key);
        _apiKeyController.clear();
      }
      final hasKey = await _credentials.hasApiKey(_provider);
      if (definition.keyRequired && !hasKey) {
        throw StateError('أدخل مفتاح API صالحاً واحفظه أولاً.');
      }
      if (mounted) {
        setState(() {
          _keySaved = hasKey;
          _providerMessage = 'حُفظت الإعدادات في التخزين الآمن على الجهاز.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _providerError = 'تعذّر حفظ إعدادات المزوّد: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _remoteBusy = false);
      }
    }
  }

  Future<void> _removeRemoteKey() async {
    setState(() {
      _remoteBusy = true;
      _providerMessage = null;
      _providerError = null;
    });
    try {
      final activeProvider = await _credentials.readActiveProvider();
      final executionMode = await _credentials.readExecutionMode();
      await _credentials.deleteApiKey(_provider);
      await _credentials.deleteSelectedModel(_provider);
      final switchedToLocal =
          executionMode == 'remote' && activeProvider == _provider;
      if (switchedToLocal) {
        await _credentials.saveExecutionMode('local');
      }
      if (mounted) {
        setState(() {
          _keySaved = false;
          _remoteModels = [];
          _selectedRemoteModel = null;
          if (switchedToLocal) _executionMode = 'local';
          _providerMessage = switchedToLocal
              ? 'حُذف مفتاح المزوّد والنموذج المحدد؛ عاد التنفيذ إلى المحلي.'
              : 'تم حذف مفتاح هذا المزوّد ونموذجه المحدد من التخزين الآمن.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _providerError = 'تعذّر حذف المفتاح: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _remoteBusy = false);
      }
    }
  }

  Future<void> _loadRemoteModels() async {
    setState(() {
      _remoteBusy = true;
      _providerMessage = null;
      _providerError = null;
    });
    try {
      final models = await _gateway.listModels(
        _provider,
        baseUrlOverride: _provider == AiProviderId.compatible
            ? _baseUrlController.text.trim()
            : null,
      );
      final saved = await _credentials.readSelectedModel(_provider);
      final selected = models.any((model) => model.id == saved)
          ? saved
          : models.first.id;
      await _credentials.saveSelectedModel(_provider, selected!);
      await _credentials.saveActiveProvider(_provider);
      if (!mounted) {
      return;
    }
      setState(() {
        _remoteModels = models;
        _selectedRemoteModel = selected;
        _providerMessage =
            'جُلبت ${models.length} نتيجة نموذج من حساب المزوّد. ليست كل النتائج بالضرورة نماذج محادثة.';
      });
    } catch (error) {
      if (mounted) {
        setState(() => _providerError = 'تعذّر جلب النماذج: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _remoteBusy = false);
      }
    }
  }

  Future<void> _saveSelectedRemoteModel(String? value) async {
    if (value == null) {
      return;
    }
    try {
      await _credentials.saveSelectedModel(_provider, value);
      await _credentials.saveActiveProvider(_provider);
      if (mounted) {
        setState(() {
          _selectedRemoteModel = value;
          _modelIdController.text = value;
          _providerMessage = 'تم حفظ النموذج الافتراضي لهذا المزوّد.';
          _providerError = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _providerError = 'تعذّر حفظ النموذج المحدد: $error');
      }
    }
  }

  Future<void> _testRemoteModel() async {
    final model = _selectedRemoteModel;
    if (model == null || _remoteBusy) {
      return;
    }
    setState(() {
      _remoteBusy = true;
      _providerMessage = 'جارٍ إرسال طلب اختبار نصي قصير…';
      _providerError = null;
    });
    try {
      final result = await _gateway.testModel(
        _provider,
        modelId: model,
        baseUrlOverride: _provider == AiProviderId.compatible
            ? _baseUrlController.text.trim()
            : null,
      );
      if (mounted) {
        final excerpt = result.length > 220
            ? result.substring(0, 220)
            : result;
        setState(() => _providerMessage = 'نجح الاتصال مع $model\n$excerpt');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _providerError = 'فشل اختبار النموذج: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _remoteBusy = false);
      }
    }
  }

  String _providerRequestErrorText(Object error) {
    if (error is AiProviderRequestException) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        return 'رفض المزوّد الطلب. تحقق من صحة المفتاح وصلاحياته وإمكانية الوصول إلى النموذج.';
      }
      if (error.statusCode == 404 && _provider == AiProviderId.huggingFace) {
        return 'لم يُعثر على هذا المعرّف ضمن نماذج المحادثة المتاحة عبر Hugging Face Inference Providers. وجود مستودع في Hub وحده لا يعني أن Router يقدّم له خدمة استدلال.';
      }
      if (error.statusCode == 404) {
        return 'لم يعثر المزوّد على هذا النموذج ضمن النماذج المتاحة لمفتاحك أو مشروعك.';
      }
      if (error.statusCode == 429) {
        return 'تجاوزت حد الطلبات أو الحصة المتاحة لدى المزوّد. راجع حدود الاستخدام ثم أعد المحاولة.';
      }
      if (error.statusCode >= 500) {
        return 'خدمة المزوّد غير متاحة مؤقتاً. حاول مجدداً بعد قليل.';
      }
    }
    if (error is TimeoutException) {
      return 'انتهت مهلة البحث عن النموذج. تحقق من الاتصال ثم أعد المحاولة.';
    }
    if (error is FormatException) return error.message;
    if (error is StateError) {
      if (error.message.toString().contains('consent')) {
        return 'فعّل موافقة الإرسال السحابي بعد قراءة التنبيه قبل استخدام نموذج خارجي.';
      }
      return error.message.toString();
    }
    return 'تعذّر الاتصال بالمزوّد. تحقق من المفتاح والاتصال بالإنترنت ثم أعد المحاولة.';
  }

  Future<void> _findModelById() async {
    final modelId = _modelIdController.text.trim();
    if (_remoteBusy) return;
    if (modelId.isEmpty) {
      setState(() => _providerError = 'أدخل معرّف النموذج أولاً.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _remoteBusy = true;
      _findingModel = true;
      _providerMessage = null;
      _providerError = null;
    });
    try {
      final model = await _gateway.findModelById(
        _provider,
        modelId: modelId,
        baseUrlOverride: _provider == AiProviderId.compatible
            ? _baseUrlController.text.trim()
            : null,
      );
      await _credentials.saveSelectedModel(_provider, model.id);
      await _credentials.saveActiveProvider(_provider);
      if (!mounted) return;
      setState(() {
        _selectedRemoteModel = model.id;
        _remoteModels = [
          model,
          ..._remoteModels.where((item) => item.id != model.id),
        ];
        _providerMessage =
            'تم العثور على المعرّف الدقيق ${model.id}. اختبر الاتصال قبل اعتماده للمهمة.';
      });
    } catch (error) {
      if (mounted) {
        setState(() => _providerError = _providerRequestErrorText(error));
      }
    } finally {
      if (mounted) {
        setState(() {
          _findingModel = false;
          _remoteBusy = false;
        });
      }
    }
  }

  Future<void> _openKeyCreationPage(String url, {bool deepgram = false}) async {
    try {
      await AndroidVideoPicker.openExternalUrl(url);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (deepgram) {
          _deepgramError = 'تعذّر فتح صفحة الحصول على المفتاح في المتصفح.';
        } else {
          _providerError = 'تعذّر فتح صفحة الحصول على المفتاح في المتصفح.';
        }
      });
    }
  }

  Future<void> _changeTaskTool(String task, String? next) async {
    if (next == null) return;
    final current = task == 'transcription'
        ? _transcriptionTool
        : _annotationTool;
    if (next == current) return;
    final title = task == 'transcription'
        ? 'تغيير أداة التفريغ'
        : 'تغيير أداة التعليق التحريري';
    final selectedLabel = switch (next) {
      'auto' => 'تلقائي',
      'whisper' => 'Whisper المحلي',
      'deepgram' => 'Deepgram السحابي',
      'qwen' => 'Qwen المحلي',
      'cloud' => 'المزوّد السحابي المحدد',
      _ => next,
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(cutawanText(dialogContext, title)),
        content: Text(
          cutawanText(dialogContext, 'هل تريد تغيير الأداة لهذه المهمة إلى ') +
              cutawanText(dialogContext, selectedLabel) +
              cutawanText(
                dialogContext,
                '؟ سيُستخدم الاختيار الجديد في عمليات المعالجة التالية.',
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cutawanText(dialogContext, 'إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(cutawanText(dialogContext, 'تأكيد التبديل')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _credentials.saveTaskTool(task, next);
      if (!mounted) return;
      setState(() {
        if (task == 'transcription') {
          _transcriptionTool = next;
        } else {
          _annotationTool = next;
        }
        _providerMessage = 'تم حفظ اختيار الأداة للمهمة.';
      });
    } catch (error) {
      if (mounted) setState(() => _error = 'تعذّر حفظ اختيار الأداة: $error');
    }
  }

  Future<void> _saveDeepgramSettings() async {
    if (_remoteBusy) return;
    setState(() {
      _remoteBusy = true;
      _deepgramMessage = null;
      _deepgramError = null;
    });
    try {
      final token = _deepgramKeyController.text.trim();
      if (token.isNotEmpty) {
        await _credentials.saveDeepgramApiKey(token);
        _deepgramKeyController.clear();
      }
      final model = _deepgramModelController.text.trim();
      await _credentials.saveDeepgramModel(model);
      final saved = await _credentials.hasDeepgramApiKey();
      if (!saved) {
        throw StateError('أدخل مفتاح Deepgram ثم احفظه.');
      }
      if (mounted) {
        setState(() {
          _deepgramKeySaved = true;
          _deepgramMessage = 'حُفظ مفتاح Deepgram ومعرّف نموذج التفريغ في التخزين الآمن.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _deepgramError = 'تعذّر حفظ إعدادات Deepgram: $error');
      }
    } finally {
      if (mounted) setState(() => _remoteBusy = false);
    }
  }

  Future<void> _loadDeepgramModels() async {
    if (_remoteBusy) return;
    setState(() {
      _remoteBusy = true;
      _deepgramMessage = null;
      _deepgramError = null;
    });
    try {
      final models = await DeepgramTranscriptionService.listModels();
      if (mounted) {
        setState(() {
          _deepgramModels = models;
          _deepgramMessage =
              'عُثر على ${models.length} نموذجاً عاماً للتعرف على الكلام من Deepgram.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _deepgramError = 'تعذّر جلب نماذج Deepgram: $error');
      }
    } finally {
      if (mounted) setState(() => _remoteBusy = false);
    }
  }

  Future<void> _setAudioCloudConsent(bool enabled) async {
    await _credentials.saveAudioCloudConsent(enabled);
    if (!enabled && _transcriptionTool == 'deepgram') {
      await _credentials.saveTaskTool('transcription', 'auto');
    }
    if (mounted) {
      setState(() {
        _audioCloudConsent = enabled;
        if (!enabled && _transcriptionTool == 'deepgram') {
          _transcriptionTool = 'auto';
          _deepgramMessage =
              'أُلغيت موافقة إرسال الصوت؛ عاد اختيار التفريغ إلى تلقائي.';
        }
      });
    }
  }

  Future<void> _removeDeepgramKey() async {
    await _credentials.deleteDeepgramApiKey();
    if (_transcriptionTool == 'deepgram') {
      await _credentials.saveTaskTool('transcription', 'auto');
    }
    if (mounted) {
      setState(() {
        _deepgramKeySaved = false;
        _deepgramModels = [];
        if (_transcriptionTool == 'deepgram') _transcriptionTool = 'auto';
        _deepgramMessage = 'حُذف مفتاح Deepgram من التخزين الآمن.';
        _deepgramError = null;
      });
    }
  }

  Future<void> _setExecutionMode(String mode) async {
    if (mode == 'remote' && !_cloudConsent) {
      setState(() => _providerError =
          'فعّل موافقة الإرسال السحابي بعد قراءة التنبيه قبل استخدام نموذج خارجي.');
      return;
    }
    if (mode == 'remote' && _selectedRemoteModel == null) {
      setState(() => _providerError = 'ابحث عن نموذج صالح أو اجلب النماذج واختر نموذجاً افتراضياً أولاً.');
      return;
    }
    await _credentials.saveExecutionMode(mode);
    if (mounted) {
      setState(() {
        _executionMode = mode;
        _providerMessage = mode == 'local'
            ? 'سيستخدم CUTAWAN نموذج Qwen المحلي عند تثبيته.'
            : 'اختير النموذج الخارجي. ستُرسل مقتطفات النص فقط بموافقتك.';
        _providerError = null;
      });
    }
  }

  Future<void> _setCloudConsent(bool enabled) async {
    await _credentials.saveCloudConsent(enabled);
    if (mounted) {
      setState(() {
        _cloudConsent = enabled;
        if (!enabled && _executionMode == 'remote') {
          _executionMode = 'local';
        }
      });
    }
    if (!enabled) {
      await _credentials.saveExecutionMode('local');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = AiProviderCatalog.byId(_provider);
    return Scaffold(
      appBar: AppBar(title: Text(cutawanText(context, 'مركز النماذج')), centerTitle: false),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding =
              constraints.maxWidth < 390 ? 16.0 : 24.0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                key: const ValueKey('models-center-list'),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  16,
                  horizontalPadding,
                  30,
                ),
                children: [
                  Text(cutawanText(context, 'النماذج المحلية'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cutawanText(context, 'اختيار الأداة لكل مهمة'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  _ExpandableHelpText(
                    key: const ValueKey('models-help-task-tools'),
                    text: 'اختر الأداة المناسبة لكل وظيفة، أو اترك الوضع تلقائياً ليستخدم CUTAWAN أفضل خيار متاح مع احترام موافقات الخصوصية.',
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey('transcription-tool-$_transcriptionTool'),
                    initialValue: _transcriptionTool,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: cutawanText(context, 'أداة استخراج الكلمات والتوقيت'),
                      prefixIcon: const Icon(Icons.graphic_eq_rounded),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'auto',
                        child: Text(cutawanText(context, 'تلقائي — الأفضل حسب الجهاز والاتصال')),
                      ),
                      DropdownMenuItem(
                        value: 'whisper',
                        child: Text(cutawanText(context, 'Whisper — محلي على الجهاز')),
                      ),
                      DropdownMenuItem(
                        value: 'deepgram',
                        child: Text(cutawanText(context, 'Deepgram — سحابي')),
                      ),
                    ],
                    onChanged: _remoteBusy ? null : (value) => _changeTaskTool('transcription', value),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey('annotation-tool-$_annotationTool'),
                    initialValue: _annotationTool,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: cutawanText(context, 'أداة التعليق واقتراح العناوين'),
                      prefixIcon: const Icon(Icons.auto_awesome_rounded),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'auto',
                        child: Text(cutawanText(context, 'تلقائي — محلي أولاً ثم سحابي عند الحاجة')),
                      ),
                      DropdownMenuItem(
                        value: 'qwen',
                        child: Text(cutawanText(context, 'Qwen — محلي على الجهاز')),
                      ),
                      DropdownMenuItem(
                        value: 'cloud',
                        child: Text(cutawanText(context, 'النموذج السحابي المحدد أدناه')),
                      ),
                    ],
                    onChanged: _remoteBusy ? null : (value) => _changeTaskTool('annotation', value),
                  ),
                  const Divider(height: 32),
                  Text(
                    cutawanText(context, 'Deepgram — تفريغ صوتي بتوقيت الكلمات'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  _ExpandableHelpText(
                    key: const ValueKey('models-help-deepgram'),
                    text: 'يُرسل ملف الصوت WAV المستخرج فقط إلى Deepgram، ولا يُرفع ملف الفيديو. يحتاج هذا إلى موافقة صوتية مستقلة.',
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _deepgramKeyController,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: cutawanText(context, 'Deepgram API token'),
                      hintText: _deepgramKeySaved
                          ? cutawanText(context, 'المفتاح محفوظ — أدخل بديلاً عند الحاجة')
                          : cutawanText(context, 'أدخل مفتاح Deepgram'),
                      prefixIcon: const Icon(Icons.key_rounded),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _deepgramModelController,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: cutawanText(context, 'معرّف نموذج التفريغ'),
                      hintText: 'nova-3',
                      prefixIcon: const Icon(Icons.model_training_outlined),
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _audioCloudConsent,
                    onChanged: _remoteBusy
                        ? null
                        : (value) => _setAudioCloudConsent(value ?? false),
                    title: Text(cutawanText(context, 'أوافق على إرسال الصوت المستخرج إلى Deepgram')),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 56),
                    child: _ExpandableHelpText(
                      key: const ValueKey('models-help-deepgram-consent'),
                      text: 'هذه الموافقة مستقلة عن إرسال نص التفريغ إلى مزوّد النماذج.',
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const ValueKey('deepgram-get-api-key'),
                        onPressed: _remoteBusy
                            ? null
                            : () => _openKeyCreationPage(
                                  'https://console.deepgram.com/',
                                  deepgram: true,
                                ),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: Text(cutawanText(context, 'الحصول على المفتاح')),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _remoteBusy ? null : _saveDeepgramSettings,
                        icon: const Icon(Icons.lock_outline),
                        label: Text(cutawanText(context, 'حفظ إعدادات Deepgram')),
                      ),
                      OutlinedButton.icon(
                        onPressed: _remoteBusy ? null : _loadDeepgramModels,
                        icon: const Icon(Icons.sync),
                        label: Text(cutawanText(context, 'جلب نماذج الكلام')),
                      ),
                      if (_deepgramKeySaved)
                        TextButton.icon(
                          onPressed: _remoteBusy ? null : _removeDeepgramKey,
                          icon: const Icon(Icons.delete_outline),
                          label: Text(cutawanText(context, 'حذف مفتاح Deepgram')),
                        ),
                    ],
                  ),
                  if (_deepgramModels.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _deepgramModels.any((m) => m.id == _deepgramModelController.text)
                          ? _deepgramModelController.text
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: cutawanText(context, 'نماذج Deepgram المتاحة'),
                      ),
                      items: _deepgramModels.map((model) => DropdownMenuItem(
                        value: model.id,
                        child: Text(model.id, overflow: TextOverflow.ellipsis),
                      )).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _deepgramModelController.text = value);
                        }
                      },
                    ),
                  ],
                  if (_deepgramError != null) ...[
                    const SizedBox(height: 10),
                    CutawanStatusNote(text: _deepgramError!),
                  ],
                  if (_deepgramMessage != null) ...[
                    const SizedBox(height: 10),
                    CutawanStatusNote(text: _deepgramMessage!),
                  ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            CutawanStatusNote(text: _error!),
          ],
          if (_busy) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(value: _progress, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 6),
            Text(
              _progress == null
                  ? cutawanText(context, 'جارٍ تجهيز النموذج…')
                  : cutawanText(context, 'اكتمل ${(_progress! * 100).round()}%'),
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 18),
          _modelCard(
            context,
            title: 'Whisper Base متعدد اللغات',
            description: 'تحويل الكلام إلى نص مع توقيت الكلمات.',
            metadata: '148 MB تقريباً · يعمل على الجهاز',
            installed: _whisperInstalled,
            onInstall: _downloadWhisper,
            onRemove: _deleteWhisper,
          ),
          const SizedBox(height: 12),
          _modelCard(
            context,
            title: 'Qwen2.5-0.5B-Instruct Q4_K_M',
            description: 'مساعد محلي لاقتراحات تحرير المقاطع.',
            metadata: '491 MB تقريباً · يعمل على الجهاز',
            installed: _qwenInstalled,
            onInstall: _downloadQwen,
            onRemove: _deleteQwen,
          ),
          if (_loading) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          const Divider(height: 36),
          Text(cutawanText(context, 'طريقة المعالجة'),
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'local',
                icon: Icon(Icons.phone_android),
                label: Text(cutawanText(context, 'محلي')),
              ),
              ButtonSegment(
                value: 'remote',
                icon: Icon(Icons.cloud_outlined),
                label: Text(cutawanText(context, 'سحابي')),
              ),
            ],
            selected: {_executionMode},
            onSelectionChanged: _remoteBusy
                ? null
                : (values) => _setExecutionMode(values.first),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _cloudConsent,
            onChanged: _remoteBusy
                ? null
                : (value) => _setCloudConsent(value ?? false),
            title: Text(cutawanText(context, 'السماح بإرسال نص التفريغ إلى مزوّد خارجي')),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 56),
            child: _ExpandableHelpText(
              key: const ValueKey('models-help-cloud-consent'),
              text: 'يُرسل نص التفريغ فقط، دون ملف الفيديو أو مفتاح API.',
            ),
          ),
          const Divider(height: 36),
          Text(cutawanText(context, 'المزوّد الخارجي'),
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<AiProviderId>(
            key: ValueKey(_provider),
            initialValue: _provider,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: cutawanText(context, 'المزوّد'),
              prefixIcon: Icon(Icons.cloud_queue_outlined),
            ),
            items: AiProviderCatalog.providers.map((item) =>
              DropdownMenuItem(
                value: item.id,
                child: Text(item.name),
              )).toList(),
            onChanged: _remoteBusy ? null : _selectProvider,
          ),
          const SizedBox(height: 6),
          _ExpandableHelpText(
            key: const ValueKey('models-help-provider'),
            text: provider.description,
          ),
          if (_provider == AiProviderId.huggingFace) ...[
            const SizedBox(height: 4),
            _ExpandableHelpText(
              key: const ValueKey('models-help-huggingface-router'),
              text: 'وجود المستودع في Hugging Face Hub لا يعني أن النموذج متاح للاستدلال؛ يجب أن يظهر عبر Inference Providers وأن يدعم واجهة المحادثة.',
            ),
          ],
          if (_provider == AiProviderId.compatible) ...[
            const SizedBox(height: 4),
            _ExpandableHelpText(
              key: const ValueKey('models-help-compatible-key'),
              text: 'مزوّد الخدمة المخصص لا يملك صفحة موحدة للمفاتيح؛ استخدم لوحة تحكم الجهة التي تستضيف عنوان الخدمة.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _baseUrlController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: cutawanText(context, 'عنوان الخدمة'),
                hintText: 'https://provider.example.com/v1/',
                prefixIcon: Icon(Icons.link),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _apiKeyController,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: provider.keyLabel,
              hintText: cutawanText(context, _keySaved
                  ? 'المفتاح محفوظ — أدخل مفتاحاً جديداً للاستبدال'
                  : 'أدخل مفتاح API'),
              prefixIcon: const Icon(Icons.key_outlined),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (provider.keyCreationUrl != null)
                OutlinedButton.icon(
                  key: const ValueKey('provider-get-api-key'),
                  onPressed: _remoteBusy
                      ? null
                      : () => _openKeyCreationPage(provider.keyCreationUrl!),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(cutawanText(context, 'الحصول على المفتاح')),
                ),
              FilledButton.tonalIcon(
                onPressed: _remoteBusy ? null : _saveRemoteSettings,
                icon: const Icon(Icons.lock_outline),
                label: Text(cutawanText(context, 'حفظ')),
              ),
              if (_keySaved) ...[
                TextButton.icon(
                  onPressed: _remoteBusy ? null : _removeRemoteKey,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(cutawanText(context, 'حذف المفتاح')),
                ),
              ],
              OutlinedButton.icon(
                onPressed: _remoteBusy ? null : _loadRemoteModels,
                icon: const Icon(Icons.sync),
                label: Text(cutawanText(context, 'جلب النماذج')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('provider-exact-model-id'),
            controller: _modelIdController,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: cutawanText(context, 'معرّف النموذج الدقيق'),
              hintText: _provider == AiProviderId.huggingFace
                  ? 'owner/model'
                  : _provider == AiProviderId.gemini
                      ? 'gemini-2.5-flash'
                      : 'model-id',
              prefixIcon: const Icon(Icons.tag_rounded),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('provider-find-model'),
            onPressed: _remoteBusy ? null : _findModelById,
            icon: _findingModel
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search_rounded),
            label: Text(cutawanText(
              context,
              _findingModel ? 'جارٍ البحث عن النموذج…' : 'البحث عن المعرّف مباشرة',
            )),
          ),
          if (_providerError != null) ...[
            const SizedBox(height: 10),
            CutawanStatusNote(text: _providerError!),
          ],
          if (_providerMessage != null) ...[
            const SizedBox(height: 10),
            CutawanStatusNote(text: _providerMessage!),
          ],
          if (_remoteModels.isNotEmpty) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              key: ValueKey('${_provider.name}:$_selectedRemoteModel'),
              initialValue: _selectedRemoteModel,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: cutawanText(context, 'النموذج الافتراضي'),
                prefixIcon: Icon(Icons.auto_awesome),
              ),
              items: _remoteModels.map((model) {
                final freeLabel = model.isFreeTrial == true
                    ? ' · توافر مجاني حسب المزوّد'
                    : '';
                return DropdownMenuItem(
                  value: model.id,
                  child: Text(
                    '${model.displayName}$freeLabel',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _remoteBusy ? null : _saveSelectedRemoteModel,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _remoteBusy ? null : _testRemoteModel,
              icon: _remoteBusy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.wifi_tethering),
              label: Text(cutawanText(context, 'اختبار الاتصال')),
            ),
          ],
          const SizedBox(height: 14),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _busy || _remoteBusy ? null : _refreshModels,
            icon: const Icon(Icons.refresh),
            label: Text(cutawanText(context, 'تحديث حالة النماذج')),
          ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _modelCard(
    BuildContext context, {
    required String title,
    required String description,
    required String metadata,
    required bool installed,
    required Future<void> Function() onInstall,
    required Future<void> Function() onRemove,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final titleWidget = Text(
                  cutawanText(context, title),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                );
                final statusChip = Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(cutawanText(context, installed ? 'متحقق' : 'غير مثبت')),
                );
                if (constraints.maxWidth < 360) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            child: Icon(Icons.memory_outlined),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: titleWidget),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: statusChip,
                      ),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      child: Icon(Icons.memory_outlined),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: titleWidget),
                    const SizedBox(width: 8),
                    statusChip,
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            _ExpandableHelpText(
              key: ValueKey('models-help-card-$title'),
              text: description,
            ),
            const SizedBox(height: 6),
            Text(
              cutawanText(context, metadata),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton.tonalIcon(
                onPressed: _busy ? null : installed ? null : onInstall,
                icon: const Icon(Icons.download_outlined),
                label: Text(cutawanText(context, installed ? 'مثبت' : 'تنزيل والتحقق')),
              ),
              if (installed) ...[
                TextButton.icon(
                  onPressed: _busy ? null : onRemove,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(cutawanText(context, 'إزالة')),
                ),
              ],
            ]),
          ],
        ),
      ),
    );
  }
}

class _ExpandableHelpText extends StatefulWidget {
  const _ExpandableHelpText({
    super.key,
    required this.text,
  });

  final String text;

  @override
  State<_ExpandableHelpText> createState() => _ExpandableHelpTextState();
}

class _ExpandableHelpTextState extends State<_ExpandableHelpText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = cutawanText(context, widget.text);
    return Semantics(
      button: true,
      expanded: _expanded,
      label: text,
      hint: cutawanText(
        context,
        _expanded ? 'انقر لطي الشرح' : 'انقر لعرض الشرح كاملاً',
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      text,
                      maxLines: _expanded ? null : 1,
                      overflow: _expanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
