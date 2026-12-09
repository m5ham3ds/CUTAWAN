import 'package:flutter/services.dart';

/// Native media operations registered with foreground and headless engines.
/// UI-only picker and external-intent methods remain on the Activity channel.
class CutawanMediaBridge {
  CutawanMediaBridge._();

  static const MethodChannel _channel =
      MethodChannel('com.cutawan.mobile/media_background');

  static Future<Map<String, dynamic>> verifyRegistration() =>
      _invokeMap('verifyHeadlessRegistration');

  static Future<int> availableStorageBytes() async {
    final response = await _channel.invokeMethod<num>('getAvailableStorageBytes');
    if (response == null || response < 0) {
      throw const FormatException('Android returned an invalid free-space value.');
    }
    return response.toInt();
  }

  static Future<Map<String, dynamic>> inspectVideo(String uri) =>
      _invokeMap('inspectVideo', <String, Object?>{'uri': uri});

  static Future<Map<String, dynamic>> fingerprintVideo(String uri) =>
      _invokeMap('fingerprintVideo', <String, Object?>{'uri': uri});

  static Future<Map<String, dynamic>> extractAudio(String uri) =>
      _invokeMap('extractAudio', <String, Object?>{'uri': uri});

  static Future<Map<String, dynamic>> analyzeFaces(String uri) =>
      _invokeMap('analyzeFaces', <String, Object?>{'uri': uri});

  static Future<Map<String, dynamic>> _invokeMap(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    final response =
        await _channel.invokeMapMethod<String, dynamic>(method, arguments);
    if (response == null) {
      throw FormatException('Android media bridge returned no $method response.');
    }
    return Map<String, dynamic>.from(response);
  }
}
