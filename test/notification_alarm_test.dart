import 'dart:convert';

import 'package:czas_na_post/data/db/app_database.dart';
import 'package:czas_na_post/data/db/repositories.dart';
import 'package:czas_na_post/data/models/models.dart';
import 'package:czas_na_post/data/repositories/settings_repository.dart';
import 'package:czas_na_post/data/services/notification_service.dart';
import 'package:czas_na_post/features/fasting/fast_controller.dart';
import 'package:czas_na_post/features/plans/plan_controller.dart';
import 'package:czas_na_post/features/plans/programs.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.proboszcz.czasnapost/native_bridge');
  late List<MethodCall> calls;

  setUp(() {
    calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == 'consumeNativeTransition') return null;
          if (call.method == 'getMaterialYouColors') return null;
          return true;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Future<(FastController, SettingsRepository, AppDatabase)> build({
    required bool loop,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final fastBox = FastRepository(db);
    final planBox = PlanRepository(db);
    final templateBox = PlanTemplateRepository(db);
    await fastBox.load();
    await planBox.load();
    await templateBox.load();
    await planBox.save(
      Plan(
        uid: 'plan-1',
        name: '16:8',
        startDate: DateTime(2026, 12, 1),
        daysJson: jsonEncode([
          ProgramDay(day: 1, fastHours: 16, startHour: 20).toJson(),
        ]),
        isActive: true,
        loopEnabled: loop,
        eatHours: 8,
      ),
    );
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance());
    final planController = PlanController(planBox, templateBox, settings);
    await planController.init();
    final fastController = FastController(
      fastBox,
      planController,
      settings,
      NotificationService(),
    );
    addTearDown(fastController.pause);
    return (fastController, settings, db);
  }

  List<String> methods() => calls.map((call) => call.method).toList();

  test('a single fast schedules a native alarm at its planned end', () async {
    final (fast, _, _) = await build(loop: false);
    await fast.startFast();
    await fast.refreshNotifications();

    final scheduled = calls.where((c) => c.method == 'scheduleFastEndAlarm');
    expect(scheduled, hasLength(1));
    final args = scheduled.single.arguments as Map;
    final expected = fast.activeFast!.start.add(
      Duration(minutes: fast.activeFast!.plannedMinutes),
    );
    expect(
      (args['atMillis'] as int) - expected.millisecondsSinceEpoch,
      0,
      reason: 'the alarm must fire exactly at the planned end',
    );
  });

  test('turning the persistent card off keeps the phase alarm', () async {
    final (fast, settings, _) = await build(loop: true);
    await fast.startFast();
    await fast.refreshNotifications();
    expect(methods(), contains('scheduleLoopAlarm'));
    calls.clear();

    await settings.setPersistentNotification(false);
    await fast.refreshNotifications();

    expect(methods(), contains('cancelFastingNotification'));
    expect(
      methods(),
      isNot(contains('cancelLoopAlarm')),
      reason: 'phase alerts must survive the card being hidden',
    );
    expect(methods(), isNot(contains('cancelFastEndAlarm')));
  });

  test('disabling notifications cancels every alarm and the card', () async {
    final (fast, settings, _) = await build(loop: false);
    await fast.startFast();
    await fast.refreshNotifications();
    calls.clear();

    await settings.setNotificationsEnabled(false);
    await fast.refreshNotifications();

    expect(methods(), contains('cancelFastingNotification'));
    expect(methods(), contains('cancelFastEndAlarm'));
    expect(methods(), contains('cancelLoopAlarm'));
    expect(methods(), contains('stopFastingService'));
    expect(methods(), isNot(contains('scheduleFastEndAlarm')));
  });
}
