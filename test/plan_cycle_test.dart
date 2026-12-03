import 'package:czas_na_post/data/db/app_database.dart';
import 'package:czas_na_post/data/db/repositories.dart';
import 'package:czas_na_post/data/models/models.dart';
import 'package:czas_na_post/data/repositories/settings_repository.dart';
import 'package:czas_na_post/features/fasting/fast_controller.dart';
import 'package:czas_na_post/features/plans/plan_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('loop catch-up rules', () {
    final boundary = DateTime(2026, 5, 1, 12);

    test('a boundary that just passed may start the next fast', () {
      expect(mayStartFastAt(boundary.add(const Duration(minutes: 5)), boundary), isTrue);
    });

    test('a boundary missed by hours is not replayed', () {
      expect(mayStartFastAt(boundary.add(const Duration(hours: 3)), boundary), isFalse);
      expect(mayStartFastAt(boundary.add(const Duration(days: 2)), boundary), isFalse);
    });

    test('a boundary in the future is not started early', () {
      expect(mayStartFastAt(boundary.subtract(const Duration(minutes: 1)), boundary), isFalse);
    });

    test('the eating window stays open only while it is running', () {
      final end = DateTime(2026, 5, 1, 20);
      expect(eatingWindowOpen(end.add(const Duration(hours: 2)), end, 8), isTrue);
      expect(eatingWindowOpen(end.add(const Duration(hours: 9)), end, 8), isFalse);
      expect(eatingWindowOpen(end, end, 0), isFalse);
    });
  });

  group('PlanController.stopCycle', () {
    late AppDatabase db;
    late PlanController controller;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      final plans = PlanRepository(db);
      final templates = PlanTemplateRepository(db);
      await plans.load();
      await templates.load();
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsRepository(await SharedPreferences.getInstance());
      controller = PlanController(plans, templates, settings);

      await plans.save(
        Plan(
          uid: 'loop-plan',
          name: '16:8',
          startDate: DateTime(2026, 5, 1),
          daysJson: '[]',
          isActive: true,
          loopEnabled: true,
          eatHours: 8,
        ),
      );
      await controller.init();
    });

    tearDown(() async {
      await db.close();
    });

    test('keeps the loop enabled so the plan can run again', () async {
      await controller.markFasting(
        start: DateTime(2026, 5, 1, 20),
        fastingHours: 16,
      );
      expect(controller.isCycleEating, isFalse);
      expect(controller.activePlanLoops, isTrue);

      await controller.stopCycle();

      expect(controller.activePlanLoops, isTrue, reason: 'the loop must survive');
      expect(controller.activePlan?.cyclePhase, isNull);
      expect(controller.activePlan?.cycleNextAt, isNull);

      await controller.markFasting(
        start: DateTime(2026, 5, 2, 18),
        fastingHours: 16,
      );
      expect(controller.activePlan?.cyclePhase, 'fasting');
    });
  });
}
