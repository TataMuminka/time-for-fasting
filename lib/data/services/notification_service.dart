import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Offline notification service. The ongoing fast card is rendered natively
/// so the background alarm receiver and the Flutter foreground use exactly the
/// same layout, plan label and progress bar.
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const fastingProgressChannel = 'fasting_progress_channel';
  static const _nativeChannel = MethodChannel(
    'com.proboszcz.czasnapost/native_bridge',
  );

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings: settings);
  }

  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<bool> requestExactAlarmPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestExactAlarmsPermission() ?? true;
  }

  Future<void> showFastComplete({
    required String title,
    required String body,
    required bool sound,
    int accentColor = 0xFF2DD4BF,
  }) async {
    await showPhaseAlert(
      title: title,
      body: body,
      sound: sound,
      accentColor: accentColor,
    );
  }

  Future<void> showPhaseAlert({
    required String title,
    required String body,
    required bool sound,
    int accentColor = 0xFF2DD4BF,
  }) async {
    try {
      await _nativeChannel.invokeMethod<bool>('showPhaseAlert', {
        'title': title,
        'body': body,
        'sound': sound,
        'accentColor': accentColor,
      });
    } catch (_) {
      // The alert is optional; a revoked permission must not break the app.
    }
  }

  Future<void> markTransitionHandled(DateTime at) async {
    try {
      await _nativeChannel.invokeMethod<bool>(
        'markTransitionHandled',
        at.millisecondsSinceEpoch,
      );
    } catch (_) {
      // Native deduplication is best-effort.
    }
  }

  Future<void> showPersistentFast({
    required String title,
    required String plan,
    required String detail1,
    required String detail2,
    required int progress,
    required DateTime chronometerBase,
    required bool countDown,
    required DateTime progressStart,
    required DateTime progressEnd,
    int accentColor = 0xFF2DD4BF,
  }) async {
    try {
      await _nativeChannel.invokeMethod<bool>('showFastingNotification', {
        'title': title,
        'plan': plan,
        'detail1': detail1,
        'detail2': detail2,
        'progress': progress,
        'chronometerBase': chronometerBase.millisecondsSinceEpoch,
        'countDown': countDown,
        'progressStart': progressStart.millisecondsSinceEpoch,
        'progressEnd': progressEnd.millisecondsSinceEpoch,
        'accentColor': accentColor,
      });
    } catch (_) {
      // Notification permissions or an unavailable channel are non-fatal.
    }
  }

  Future<void> cancelPersistentFast() async {
    try {
      await _nativeChannel.invokeMethod<bool>('cancelFastingNotification');
    } catch (_) {
      // The native notification may already be gone.
    }
  }

  Future<DateTime?> consumeNativeTransition() async {
    try {
      final millis = await _nativeChannel.invokeMethod<num>(
        'consumeNativeTransition',
      );
      if (millis == null || millis <= 0) return null;
      return DateTime.fromMillisecondsSinceEpoch(millis.toInt());
    } catch (_) {
      return null;
    }
  }

  Future<void> startFastingService() async {
    try {
      await _nativeChannel.invokeMethod<bool>('startFastingService');
    } catch (_) {
      // Background service is optional; foreground timers still work.
    }
  }

  Future<void> stopFastingService() async {
    try {
      await _nativeChannel.invokeMethod<bool>('stopFastingService');
    } catch (_) {
      // Background service is optional.
    }
  }

  Future<void> scheduleLoopAlarm({
    required String mode,
    required int fastingHours,
    required int eatingHours,
    required DateTime nextAt,
    required bool nextPhaseEating,
    required String eatingTitle,
    required String fastingTitle,
    required String labelNextFast,
    required String labelTarget,
    required String labelEnd,
    required String labelStart,
    required String labelFast,
    required String labelBreak,
    required String alertFastEnd,
    required String alertFastStart,
    required bool soundFastEnd,
    required bool soundCycleStart,
    int accentColor = 0xFF2DD4BF,
  }) async {
    try {
      await _nativeChannel.invokeMethod<bool>('scheduleLoopAlarm', {
        'mode': mode,
        'fastingHours': fastingHours,
        'eatingHours': eatingHours,
        'nextAtMillis': nextAt.millisecondsSinceEpoch,
        'phase': nextPhaseEating ? 'eating' : 'fasting',
        'eatingTitle': eatingTitle,
        'fastingTitle': fastingTitle,
        'labelNextFast': labelNextFast,
        'labelTarget': labelTarget,
        'labelEnd': labelEnd,
        'labelStart': labelStart,
        'labelFast': labelFast,
        'labelBreak': labelBreak,
        'alertFastEnd': alertFastEnd,
        'alertFastStart': alertFastStart,
        'soundFastEnd': soundFastEnd,
        'soundCycleStart': soundCycleStart,
        'accentColor': accentColor,
      });
    } catch (_) {
      // Native alarm scheduling is optional.
    }
  }

  Future<void> scheduleFastEndAlarm({
    required DateTime at,
    required String title,
    required String body,
    required bool sound,
    int accentColor = 0xFF2DD4BF,
  }) async {
    try {
      await _nativeChannel.invokeMethod<bool>('scheduleFastEndAlarm', {
        'atMillis': at.millisecondsSinceEpoch,
        'title': title,
        'body': body,
        'sound': sound,
        'accentColor': accentColor,
      });
    } catch (_) {
      // Native alarm scheduling is optional.
    }
  }

  Future<void> cancelFastEndAlarm() async {
    try {
      await _nativeChannel.invokeMethod<bool>('cancelFastEndAlarm');
    } catch (_) {
      // Native alarm scheduling is optional.
    }
  }

  Future<void> cancelLoopAlarm() async {
    try {
      await _nativeChannel.invokeMethod<bool>('cancelLoopAlarm');
    } catch (_) {
      // Native alarm scheduling is optional.
    }
  }
}
