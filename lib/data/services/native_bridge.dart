import 'dart:convert';

import 'package:flutter/services.dart';

/// Contract between Dart and the Android host. Mirrors the project's
/// native bridge channel.
class NativeBridge {
  NativeBridge({MethodChannel? channel})
    : _channel =
          channel ??
          const MethodChannel('com.proboszcz.czasnapost/native_bridge');

  final MethodChannel _channel;

  Future<bool> isNotificationsAllowed() async =>
      await _channel.invokeMethod<bool>('isNotificationsAllowed') ?? false;

  Future<bool> requestNotificationPermission() async =>
      await _channel.invokeMethod<bool>(
        'requestPermissionToSendNotifications',
      ) ??
      false;

  Future<bool> requestExactAlarmPermission() async =>
      await _channel.invokeMethod<bool>('requestExactAlarmPermission') ?? false;

  Future<bool> showNotificationConfigPage() async =>
      await _channel.invokeMethod<bool>('showNotificationConfigPage') ?? false;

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

  Future<bool> updateContext(Map<String, Object?> context) async =>
      await _channel.invokeMethod<bool>('updateContext', jsonEncode(context)) ??
      false;

  Future<bool> setActiveGroupId(String? groupId) async =>
      await _channel.invokeMethod<bool>('setActiveGroupId', {
        'groupId': groupId,
      }) ??
      false;

  Future<Map<String, Object?>> drainPendingHistory() async {
    final result = await _channel.invokeMethod<Map<Object?, Object?>>(
      'drainPendingHistory',
    );
    return result?.map((key, value) => MapEntry(key.toString(), value)) ??
        <String, Object?>{};
  }

  Future<bool> ackPendingHistory() async =>
      await _channel.invokeMethod<bool>('ackPendingHistory') ?? false;

  Future<bool> clearGroupNotifications(String groupId) async =>
      await _channel.invokeMethod<bool>('clearGroupNotifications', {
        'groupId': groupId,
      }) ??
      false;
}
