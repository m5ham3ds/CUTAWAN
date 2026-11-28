import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NotificationPermissionService {
  NotificationPermissionService._();

  static const MethodChannel _channel =
      MethodChannel('com.cutawan.mobile/media');

  static String? _syncedLanguage;

  static Future<bool> request() async {
    try {
      return await _channel.invokeMethod<bool>(
            'requestNotificationPermission',
          ) ??
          false;
    } on PlatformException catch (error) {
      debugPrint('CUTAWAN notification permission request failed: ${error.code}');
      return false;
    } on MissingPluginException {
      debugPrint('CUTAWAN notification permission channel is unavailable.');
      return false;
    }
  }

  static Future<void> syncLanguage(String languageCode) async {
    final language = languageCode == 'ar' ? 'ar' : 'en';
    if (_syncedLanguage == language) return;
    try {
      final applied = await _channel.invokeMethod<bool>(
            'setNotificationLanguage',
            {'language': language},
          ) ??
          false;
      if (applied) _syncedLanguage = language;
    } on PlatformException catch (error) {
      debugPrint('CUTAWAN notification language sync failed: ${error.code}');
    } on MissingPluginException {
      debugPrint('CUTAWAN notification channel is not ready for language sync.');
    }
  }

  static Future<bool> openSettings() async {
    try {
      return await _channel.invokeMethod<bool>(
            'openNotificationSettings',
          ) ??
          false;
    } on PlatformException catch (error) {
      debugPrint('CUTAWAN notification settings could not be opened: ${error.code}');
      return false;
    } on MissingPluginException {
      debugPrint('CUTAWAN notification channel is unavailable.');
      return false;
    }
  }

  static Future<bool> showProcessing({
    required String projectId,
    required String stage,
    required double progress,
  }) async {
    return _invokeNotification(
      'showProcessingNotification',
      {
        'projectId': projectId,
        'stage': stage,
        'progress': (progress * 100).round().clamp(0, 100),
      },
    );
  }

  static Future<bool> finishProcessing({
    required String projectId,
    required String status,
    required String stage,
  }) async {
    return _invokeNotification(
      'finishProcessingNotification',
      {
        'projectId': projectId,
        'status': status,
        'stage': stage,
      },
    );
  }

  static Future<bool> _invokeNotification(
    String method,
    Map<String, Object?> arguments,
  ) async {
    try {
      return await _channel.invokeMethod<bool>(method, arguments) ?? false;
    } on PlatformException catch (error) {
      debugPrint('CUTAWAN notification update failed: ${error.code}');
      return false;
    } on MissingPluginException {
      debugPrint('CUTAWAN notification channel is unavailable.');
      return false;
    }
  }
}
