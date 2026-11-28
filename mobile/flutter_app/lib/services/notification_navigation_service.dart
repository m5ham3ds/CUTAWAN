import 'package:flutter/services.dart';

typedef NotificationProjectHandler = void Function(String projectId);

class NotificationNavigationService {
  NotificationNavigationService._();

  static const MethodChannel _channel =
      MethodChannel('com.cutawan.mobile/navigation');

  static void bind(NotificationProjectHandler onOpenProject) {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'openProject') return;
      final arguments = call.arguments;
      if (arguments is Map) {
        final projectId = arguments['projectId'];
        if (projectId is String && projectId.isNotEmpty) {
          onOpenProject(projectId);
        }
      }
    });
  }

  static Future<String?> consumePendingProject() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'consumePendingNotificationNavigation',
      );
      final projectId = result?['projectId'];
      return projectId is String && projectId.isNotEmpty ? projectId : null;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static void unbind() => _channel.setMethodCallHandler(null);
}
