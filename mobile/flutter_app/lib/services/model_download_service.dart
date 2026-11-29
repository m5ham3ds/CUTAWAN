import 'package:flutter/services.dart';

enum ModelDownloadState {
  notFound,
  queued,
  running,
  succeeded,
  failed,
  cancelled,
}

class ModelDownloadSnapshot {
  const ModelDownloadSnapshot({
    required this.modelId,
    required this.state,
    required this.progress,
    required this.receivedBytes,
    required this.totalBytes,
    this.workId,
    this.error,
  });

  final String modelId;
  final ModelDownloadState state;
  final double progress;
  final int receivedBytes;
  final int totalBytes;
  final String? workId;
  final String? error;

  bool get isActive =>
      state == ModelDownloadState.queued ||
      state == ModelDownloadState.running;

  factory ModelDownloadSnapshot.fromMap(Map<String, Object?> map) {
    final rawState = map['state'] as String? ?? 'not_found';
    final state = ModelDownloadState.values.firstWhere(
      (value) => value.name == rawState,
      orElse: () => ModelDownloadState.notFound,
    );
    final received = (map['receivedBytes'] as num?)?.toInt() ?? 0;
    final total = (map['totalBytes'] as num?)?.toInt() ?? 0;
    final rawProgress = (map['progress'] as num?)?.toDouble();
    final fraction = rawProgress == null
        ? (total <= 0 ? 0 : received / total)
        : rawProgress > 1
            ? rawProgress / 100
            : rawProgress;
    return ModelDownloadSnapshot(
      modelId: map['modelId'] as String? ?? '',
      state: state,
      progress: fraction.clamp(0.0, 1.0).toDouble(),
      receivedBytes: received,
      totalBytes: total,
      workId: map['workId'] as String?,
      error: map['error'] as String?,
    );
  }
}

/// Android WorkManager bridge for checksum-pinned, app-private model downloads.
/// Leaving or disposing the Flutter screen never cancels the native worker.
class ModelDownloadService {
  ModelDownloadService._();

  static const MethodChannel _channel =
      MethodChannel('com.cutawan.mobile/media');

  static Future<String> start({
    required String modelId,
    required String displayName,
    required String url,
    required String targetPath,
    required int expectedBytes,
    required String expectedSha256,
  }) async {
    if (modelId.trim().isEmpty ||
        displayName.trim().isEmpty ||
        targetPath.trim().isEmpty ||
        expectedBytes <= 0 ||
        expectedSha256.length != 64 ||
        !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(expectedSha256)) {
      throw const FormatException('بيانات تنزيل النموذج غير صالحة.');
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.toLowerCase() != 'huggingface.co' ||
        uri.userInfo.isNotEmpty) {
      throw const FormatException('يجب أن يبدأ رابط النموذج من Hugging Face عبر HTTPS.');
    }
    final result = await _channel.invokeMapMethod<String, Object?>(
      'startModelDownload',
      <String, Object?>{
        'modelId': modelId,
        'displayName': displayName,
        'url': uri.toString(),
        'targetPath': targetPath,
        'expectedBytes': expectedBytes,
        'expectedSha256': expectedSha256.toLowerCase(),
      },
    );
    final workId = result?['workId'];
    if (workId is! String || workId.isEmpty) {
      throw const FormatException('لم يؤكد Android بدء تنزيل النموذج.');
    }
    return workId;
  }

  static Future<ModelDownloadSnapshot> status(String modelId) async {
    if (modelId.trim().isEmpty) {
      throw const FormatException('Model ID is required.');
    }
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'getModelDownloadStatus',
        <String, Object?>{'modelId': modelId},
      );
      if (result == null) {
        throw const FormatException('لم يُرجع Android حالة تنزيل النموذج.');
      }
      return ModelDownloadSnapshot.fromMap(result);
    } on MissingPluginException {
      return ModelDownloadSnapshot(
        modelId: modelId,
        state: ModelDownloadState.notFound,
        progress: 0,
        receivedBytes: 0,
        totalBytes: 0,
      );
    } on PlatformException {
      return ModelDownloadSnapshot(
        modelId: modelId,
        state: ModelDownloadState.notFound,
        progress: 0,
        receivedBytes: 0,
        totalBytes: 0,
      );
    }
  }

  static Future<void> cancel(String modelId) async {
    if (modelId.trim().isEmpty) {
      throw const FormatException('Model ID is required.');
    }
    final cancelled = await _channel.invokeMethod<bool>(
      'cancelModelDownload',
      <String, Object?>{'modelId': modelId},
    );
    if (cancelled != true) {
      throw StateError('Android did not confirm model-download cancellation.');
    }
  }
}
