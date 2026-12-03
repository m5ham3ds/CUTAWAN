import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'ai_model_gateway.dart';

typedef AiModelLibraryDirectoryProvider = Future<Directory> Function();

class AiModelLibraryRecord {
  const AiModelLibraryRecord({
    required this.model,
    required this.source,
    required this.addedAtUtc,
    required this.lastSeenAtUtc,
  });

  final AiModelChoice model;
  final String source;
  final DateTime addedAtUtc;
  final DateTime lastSeenAtUtc;

  Map<String, dynamic> toJson() => {
        'model': model.toStorageJson(),
        'source': source,
        'addedAtUtc': addedAtUtc.toUtc().toIso8601String(),
        'lastSeenAtUtc': lastSeenAtUtc.toUtc().toIso8601String(),
      };

  factory AiModelLibraryRecord.fromJson(Map<String, dynamic> json) {
    final rawModel = json['model'];
    if (rawModel is! Map<String, dynamic>) {
      throw const FormatException('Model-library record has no model object.');
    }
    final addedValue = json['addedAtUtc'];
    final seenValue = json['lastSeenAtUtc'];
    final added = DateTime.tryParse(addedValue is String ? addedValue : '');
    final seen = DateTime.tryParse(seenValue is String ? seenValue : '');
    return AiModelLibraryRecord(
      model: AiModelChoice.fromStorageJson(rawModel),
      source: (json['source'] as String?) ?? 'imported',
      addedAtUtc: added?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      lastSeenAtUtc: seen?.toUtc() ??
          added?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

/// Local, credential-independent model metadata. No API keys or tokens are
/// accepted by this store. Refreshes only update known records; missing entries
/// are never deleted because a provider may return a filtered/partial catalog.
class AiModelLibraryStore {
  AiModelLibraryStore({
    AiModelLibraryDirectoryProvider? directoryProvider,
  }) : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  AiModelLibraryStore.inMemory() : _directoryProvider = null;

  static const fileName = 'ai_model_library.json';
  static const schemaVersion = 1;
  static const maxModels = 2500;

  final AiModelLibraryDirectoryProvider? _directoryProvider;
  final Map<String, AiModelLibraryRecord> _records = {};
  Future<void>? _loadOperation;
  Future<void> _queue = Future<void>.value();

  String _key(AiProviderId provider, String id) => '${provider.name}:$id';

  Future<void> load() => _loadOperation ??= _loadFromDisk();

  Future<void> _loadFromDisk() async {
    final directoryProvider = _directoryProvider;
    if (directoryProvider == null) return;
    final directory = await directoryProvider();
    final file = File('${directory.path}${Platform.pathSeparator}$fileName');
    if (!await file.exists()) return;
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map<String, dynamic> ||
        decoded['schemaVersion'] != schemaVersion ||
        decoded['models'] is! List) {
      throw const FormatException(
        'The local AI model library is invalid; its existing file was not overwritten.',
      );
    }
    final models = decoded['models'] as List;
    if (models.length > maxModels) {
      throw const FormatException(
        'The local AI model library exceeds its safe record limit.',
      );
    }
    for (final raw in models) {
      if (raw is! Map<String, dynamic>) continue;
      try {
        final record = AiModelLibraryRecord.fromJson(raw);
        _records[_key(record.model.provider, record.model.id)] = record;
      } on FormatException {
        // Keep valid records, but do not replace or delete the source file here.
        continue;
      }
    }
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        await load();
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<void> _persist() async {
    final directoryProvider = _directoryProvider;
    if (directoryProvider == null) return;
    final directory = await directoryProvider();
    await directory.create(recursive: true);
    final file = File('${directory.path}${Platform.pathSeparator}$fileName');
    final temporary = File('${file.path}.tmp');
    final models = _records.values
        .map((record) => record.toJson())
        .toList(growable: false);
    try {
      await temporary.writeAsString(
        jsonEncode({'schemaVersion': schemaVersion, 'models': models}),
        flush: true,
      );
      await temporary.rename(file.path);
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }

  AiModelChoice _mergeModel(AiModelChoice previous, AiModelChoice incoming) {
    if (incoming.capabilitiesKnown) {
      final keepVerified = previous.textCompletionVerified &&
          incoming.supportsTask(AiModelTask.textAnnotation);
      return incoming.copyWith(
        textCompletionVerified:
            incoming.textCompletionVerified || keepVerified,
      );
    }
    return AiModelChoice(
      id: incoming.id,
      provider: incoming.provider,
      label: incoming.label ?? previous.label,
      isFreeTrial: incoming.isFreeTrial ?? previous.isFreeTrial,
      contextLength: incoming.contextLength ?? previous.contextLength,
      isAvailableForInference:
          incoming.isAvailableForInference ?? previous.isAvailableForInference,
      inferenceProviders: incoming.inferenceProviders.isNotEmpty
          ? incoming.inferenceProviders
          : previous.inferenceProviders,
      category: previous.category,
      inputModalities: previous.inputModalities,
      outputModalities: previous.outputModalities,
      capabilitiesKnown: previous.capabilitiesKnown,
      textCompletionVerified: previous.textCompletionVerified,
    );
  }

  Future<void> upsert(
    AiModelChoice model, {
    required String source,
  }) =>
      upsertAll([model], source: source);

  Future<void> upsertAll(
    Iterable<AiModelChoice> models, {
    required String source,
  }) =>
      _serialized(() async {
        final now = DateTime.now().toUtc();
        for (final incoming in models) {
          if (incoming.id.trim().isEmpty || incoming.id.length > 512) continue;
          final key = _key(incoming.provider, incoming.id);
          final existing = _records[key];
          final merged = existing == null
              ? incoming
              : _mergeModel(existing.model, incoming);
          _records[key] = AiModelLibraryRecord(
            model: merged,
            source: source,
            addedAtUtc: existing?.addedAtUtc ?? now,
            lastSeenAtUtc: now,
          );
        }
        if (_records.length > maxModels) {
          throw StateError(
            'The local model library reached its safe limit ($maxModels). Remove unused records before adding more.',
          );
        }
        await _persist();
      });

  Future<List<AiModelLibraryRecord>> list({
    AiProviderId? provider,
    AiModelCategory? category,
  }) async {
    await load();
    final records = _records.values.where((record) {
      if (provider != null && record.model.provider != provider) {
        return false;
      }
      if (category != null && record.model.category != category) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.model.displayName.toLowerCase().compareTo(
            b.model.displayName.toLowerCase(),
          ));
    return List.unmodifiable(records);
  }

  Future<AiModelLibraryRecord?> find(
    AiProviderId provider,
    String modelId,
  ) async {
    await load();
    return _records[_key(provider, modelId)];
  }

  Future<void> markTextCompletionVerified(
    AiProviderId provider,
    String modelId,
  ) =>
      _serialized(() async {
        final key = _key(provider, modelId);
        final existing = _records[key];
        if (existing == null) {
          throw StateError(
            'Add the discovered model to the local library before testing it.',
          );
        }
        if (existing.model.isKnownIncompatibleWithTextAnnotation) {
          throw StateError(
            'This model is catalogued for ${existing.model.category.name}, not text annotation.',
          );
        }
        final model = existing.model;
        final verified = model.copyWith(
          category: model.capabilitiesKnown
              ? model.category
              : AiModelCategory.text,
          inputModalities: model.capabilitiesKnown
              ? model.inputModalities
              : const ['text'],
          outputModalities: model.capabilitiesKnown
              ? model.outputModalities
              : const ['text'],
          capabilitiesKnown: true,
          textCompletionVerified: true,
        );
        _records[key] = AiModelLibraryRecord(
          model: verified,
          source: 'successful_text_completion_test',
          addedAtUtc: existing.addedAtUtc,
          lastSeenAtUtc: DateTime.now().toUtc(),
        );
        await _persist();
      });

  Future<bool> canUseForTask(
    AiProviderId provider,
    String modelId,
    AiModelTask task,
  ) async {
    final record = await find(provider, modelId);
    return record?.model.supportsTask(task) ?? false;
  }

  Future<void> remove(AiProviderId provider, String modelId) =>
      _serialized(() async {
        _records.remove(_key(provider, modelId));
        await _persist();
      });
}
