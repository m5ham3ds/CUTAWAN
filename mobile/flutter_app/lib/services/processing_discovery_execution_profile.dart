import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'ai_model_gateway.dart';
import 'ai_model_library_store.dart';
import 'qwen_model_manager.dart';

/// A non-secret description of the model execution environment.
///
/// API keys, access tokens and raw provider endpoints are deliberately never
/// serialized into a WorkManager request or a project artifact.
class ProcessingDiscoveryExecutionProfile {
  const ProcessingDiscoveryExecutionProfile._();

  static Future<Map<String, Object?>> load() async {
    final credentials = AiCredentialStore();
    final taskTool = await credentials.readTaskTool('annotation');
    final legacyExecutionMode = await credentials.readExecutionMode();
    final provider = await credentials.readActiveProvider();
    final modelId = await credentials.readSelectedModel(provider);
    final hasTextConsent = await credentials.hasCloudConsent();
    final providerKeyAvailable = provider == AiProviderId.compatible ||
        await credentials.hasApiKey(provider);
    final baseUrl = await credentials.readBaseUrl(provider);
    final modelRecord = modelId == null || modelId.isEmpty
        ? null
        : await AiModelLibraryStore().find(provider, modelId);
    final model = modelRecord?.model;

    final localModel = <String, Object?>{
      'id': QwenModelManager.modelId,
      'revision': QwenModelManager.modelRevision,
      'sha256': QwenModelManager.sha256Hex,
      'installed': false,
    };
    try {
      final file = await QwenModelManager().findInstalled();
      if (file != null) {
        localModel
          ..['installed'] = true
          ..['sizeBytes'] = await file.length();
      }
    } catch (error) {
      // Record only the error type. Paths and file contents stay private.
      localModel['verificationErrorType'] = error.runtimeType.toString();
    }

    final normalizedBase = baseUrl?.trim();
    return <String, Object?>{
      'schemaVersion': 3,
      'taskTool': taskTool,
      'legacyExecutionMode': legacyExecutionMode,
      'provider': provider.name,
      'selectedModelId': modelId,
      // Hash the configured endpoint rather than persisting a potentially
      // sensitive path or tenant identifier in WorkManager's database.
      'providerBaseUrlSha256': normalizedBase == null || normalizedBase.isEmpty
          ? null
          : sha256.convert(utf8.encode(normalizedBase)).toString(),
      'providerKeyAvailable': providerKeyAvailable,
      'cloudTextConsent': hasTextConsent,
      'selectedModel': model == null
          ? null
          : <String, Object?>{
              'category': model.category.name,
              'capabilitiesKnown': model.capabilitiesKnown,
              'inputModalities': [...model.inputModalities]..sort(),
              'outputModalities': [...model.outputModalities]..sort(),
              'textCompletionVerified': model.textCompletionVerified,
              'contextLength': model.contextLength,
              'source': modelRecord!.source,
              'lastSeenAtUtc': modelRecord.lastSeenAtUtc.toUtc().toIso8601String(),
            },
      'localModel': localModel,
    };
  }

  static String encode(Map<String, Object?> value) => jsonEncode(value);
}
