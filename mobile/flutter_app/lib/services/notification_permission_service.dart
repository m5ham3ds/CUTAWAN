import 'package:flutter/services.dart';

class NotificationPermissionService {
  NotificationPermissionService._();

  static const MethodChannel _channel =
      MethodChannel('com.cutawan.mobile/media');

  static Future<bool> request() async {
    try {
      return await _channel.invokeMethod<bool>(
            'requestNotificationPermission',
          ) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
