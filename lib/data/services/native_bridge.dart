import 'package:flutter/services.dart';

/// Contract between Dart and the Android host. Mirrors the project's
/// native bridge channel.
///
/// Only the calls the app actually makes are kept here; the Android side still
/// answers a few older channels until it is cleaned up in a separate pass.
class NativeBridge {
  NativeBridge({MethodChannel? channel})
    : _channel =
          channel ??
          const MethodChannel('com.proboszcz.czasnapost/native_bridge');

  final MethodChannel _channel;

  Future<List<int>?> materialYouColors() async {
    final raw = await _channel.invokeMethod<List<Object?>>(
      'getMaterialYouColors',
    );
    if (raw == null || raw.length != 65) return null;
    return [
      for (final value in raw)
        if (value is num) value.toInt() & 0xFFFFFFFF else 0,
    ];
  }

  Future<bool> setAppLocale(
    String languageCode, {
    required String statusName,
    required String statusDescription,
    required String alertsName,
    required String alertsDescription,
  }) async =>
      await _channel.invokeMethod<bool>('setAppLocale', {
        'language': languageCode,
        'statusName': statusName,
        'statusDescription': statusDescription,
        'alertsName': alertsName,
        'alertsDescription': alertsDescription,
      }) ??
      false;
}
