import 'package:cutawan_mobile/services/notification_permission_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('com.cutawan.mobile/media');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <MethodCall>[];
  var notificationsEnabled = true;

  setUp(() {
    calls.clear();
    notificationsEnabled = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'requestNotificationPermission':
          return notificationsEnabled;
        case 'openNotificationSettings':
        case 'setNotificationLanguage':
        case 'showProcessingNotification':
        case 'finishProcessingNotification':
          return notificationsEnabled;
        default:
          throw MissingPluginException('Unexpected method: ${call.method}');
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  test('request returns the actual Android permission result', () async {
    expect(await NotificationPermissionService.request(), isTrue);
    notificationsEnabled = false;
    expect(await NotificationPermissionService.request(), isFalse);
    expect(
      calls.map((call) => call.method),
      everyElement('requestNotificationPermission'),
    );
  });

  test('selected language is passed to the native notification channel', () async {
    await NotificationPermissionService.syncLanguage('ar');

    expect(calls.single.method, 'setNotificationLanguage');
    expect(calls.single.arguments, {'language': 'ar'});
  });

  test('blocked permission can open the Android notification settings page', () async {
    expect(await NotificationPermissionService.openSettings(), isTrue);
    expect(calls.single.method, 'openNotificationSettings');
  });

  test('processing notifications carry the project, stage and bounded progress', () async {
    final result = await NotificationPermissionService.showProcessing(
      projectId: 'project-42',
      stage: 'transcribing',
      progress: 0.456,
    );

    expect(result, isTrue);
    expect(calls.single.method, 'showProcessingNotification');
    expect(calls.single.arguments, {
      'projectId': 'project-42',
      'stage': 'transcribing',
      'progress': 46,
    });
  });

  test('completion notification reports the final status and stage', () async {
    final result = await NotificationPermissionService.finishProcessing(
      projectId: 'project-42',
      status: 'failed',
      stage: 'reframing',
    );

    expect(result, isTrue);
    expect(calls.single.method, 'finishProcessingNotification');
    expect(calls.single.arguments, {
      'projectId': 'project-42',
      'status': 'failed',
      'stage': 'reframing',
    });
  });

  test('notification calls return false when notifications are disabled', () async {
    notificationsEnabled = false;

    expect(
      await NotificationPermissionService.showProcessing(
        projectId: 'project-42',
        stage: 'queued',
        progress: 0,
      ),
      isFalse,
    );
    expect(
      await NotificationPermissionService.finishProcessing(
        projectId: 'project-42',
        status: 'cancelled',
        stage: 'transcribing',
      ),
      isFalse,
    );
  });
}
