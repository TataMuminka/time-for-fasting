import 'package:czas_na_post/data/db/app_database.dart';
import 'package:czas_na_post/data/db/repositories.dart';
import 'package:czas_na_post/data/models/models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('FastRepository', () {
    late FastRepository repo;

    setUp(() async {
      repo = FastRepository(db);
      await repo.load();
    });

    test('start stores an active fast and active() returns it', () async {
      final fast = await repo.start(
        targetHours: 18,
        planName: '18:6',
        note: 'first',
      );

      expect(fast.id, greaterThan(0));
      expect(fast.uid, isNotEmpty);
      expect(fast.end, isNull);
      expect(repo.count(), 1);
      expect(repo.active()!.id, fast.id);
      expect(repo.history(), hasLength(1));
    });

    test('stop sets the end and clears the active fast', () async {
      final fast = await repo.start(targetHours: 16);
      await repo.stop(fast);

      expect(repo.active(), isNull);
      final stored = repo.history().single;
      expect(stored.end, isNotNull);
      expect(stored.duration.inSeconds, greaterThanOrEqualTo(0));
    });

    test('update keeps a single record instead of duplicating it', () async {
      final fast = await repo.start(targetHours: 16);
      fast.rating = 4;
      fast.note = 'felt good';
      await repo.update(fast);

      expect(repo.count(), 1);
      final stored = repo.history().single;
      expect(stored.id, fast.id);
      expect(stored.rating, 4);
      expect(stored.note, 'felt good');
    });

    test('delete removes the record', () async {
      final fast = await repo.start(targetHours: 16);
      await repo.delete(fast);

      expect(repo.count(), 0);
      expect(repo.history(), isEmpty);
      expect(repo.active(), isNull);
    });

    test('activeAll sorts by start descending', () async {
      final now = DateTime.now();
      await repo.start(start: now.subtract(const Duration(hours: 5)));
      final newest = await repo.start(start: now);

      final active = repo.activeAll();
      expect(active, hasLength(2));
      expect(active.first.id, newest.id);
    });

    test('closeStaleActive keeps the given fast and closes the others', () async {
      final now = DateTime.now();
      final keep = await repo.start(targetHours: 16);
      final staleFinished = await repo.start(
        start: now.subtract(const Duration(hours: 20)),
        targetHours: 16,
      );
      final staleRunning = await repo.start(
        start: now.subtract(const Duration(hours: 1)),
        targetHours: 16,
      );

      await repo.closeStaleActive(keepId: keep.id);

      final all = repo.history();
      expect(all.firstWhere((entry) => entry.id == keep.id).end, isNull);

      final finished = all.firstWhere((entry) => entry.id == staleFinished.id);
      final plannedEnd = staleFinished.start.add(const Duration(hours: 16));
      expect(
        finished.end!.difference(plannedEnd).inSeconds.abs(),
        lessThan(2),
        reason: 'a stale fast that passed its target ends at the target',
      );

      final running = all.firstWhere((entry) => entry.id == staleRunning.id);
      expect(
        running.end!.difference(now).inSeconds.abs(),
        lessThan(5),
        reason: 'a stale fast inside its target ends now',
      );
    });
  });

  group('PlanRepository', () {
    late PlanRepository repo;

    setUp(() async {
      repo = PlanRepository(db);
      await repo.load();
    });

    Plan plan(String uid, {bool isActive = false, String name = 'Plan'}) => Plan(
      uid: uid,
      name: name,
      startDate: DateTime(2026, 3, 1),
      daysJson: '[]',
      isActive: isActive,
    );

    test('save activates a plan and deactivateAll clears it', () async {
      await repo.save(plan('a', isActive: true));
      expect(repo.active()!.uid, 'a');

      await repo.deactivateAll();
      expect(repo.active(), isNull);
      expect(repo.all(), hasLength(1));
    });

    test('saving an edited plan updates it in place', () async {
      final entry = plan('a', isActive: true);
      await repo.save(entry);
      entry.name = 'Renamed';
      await repo.save(entry);

      expect(repo.all(), hasLength(1));
      expect(repo.active()!.name, 'Renamed');
      expect(repo.active()!.id, entry.id);
    });
  });

  group('PlanTemplateRepository', () {
    late PlanTemplateRepository repo;

    setUp(() async {
      repo = PlanTemplateRepository(db);
      await repo.load();
    });

    test('save and delete round trip', () async {
      final template = PlanTemplate(
        uid: 't1',
        name: '100:6',
        daysJson: '[]',
        fastingHours: 100,
        eatHours: 6,
        isLoopEnabled: true,
      );
      await repo.save(template);

      expect(repo.all(), hasLength(1));
      expect(repo.all().single.fastingHours, 100);

      await repo.delete(template);
      expect(repo.all(), isEmpty);
    });

    test('all() is sorted by creation date descending', () async {
      await repo.save(
        PlanTemplate(
          uid: 'old',
          name: 'old',
          daysJson: '[]',
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      await repo.save(
        PlanTemplate(
          uid: 'new',
          name: 'new',
          daysJson: '[]',
          createdAt: DateTime(2026, 2, 1),
        ),
      );

      expect(repo.all().first.uid, 'new');
    });
  });

  group('TrackingRepository', () {
    late TrackingRepository repo;

    setUp(() async {
      repo = TrackingRepository(db);
      await repo.load();
    });

    test('weights are returned newest first and can be deleted', () async {
      final now = DateTime.now();
      await repo.addWeight(WeightEntry(uid: 'w2', date: now, value: 71.2));
      await repo.addWeight(
        WeightEntry(
          uid: 'w1',
          date: now.subtract(const Duration(days: 1)),
          value: 71.8,
        ),
      );

      expect(repo.weights().map((entry) => entry.uid), ['w2', 'w1']);
      expect(repo.weights().first.value, 71.2);

      await repo.deleteWeight(repo.weights().first);
      expect(repo.weights().single.uid, 'w1');
    });

    test('waterTodayMl counts only entries from today', () async {
      final now = DateTime.now();
      await repo.addWater(WaterEntry(uid: 'a', date: now, amountMl: 250));
      await repo.addWater(WaterEntry(uid: 'b', date: now, amountMl: 300));
      await repo.addWater(
        WaterEntry(
          uid: 'c',
          date: now.subtract(const Duration(days: 1)),
          amountMl: 500,
        ),
      );

      expect(repo.waterTodayMl(), 550);
    });

    test('blood and body entries keep their optional values', () async {
      final date = DateTime(2026, 3, 10, 9);
      await repo.addBlood(
        BloodEntry(
          uid: 'b1',
          date: date,
          glucose: 90,
          ketones: 1.4,
          unit: 'mg/dL',
        ),
      );
      await repo.addBody(
        BodyEntry(uid: 'c1', date: date, waistCm: 88, chestCm: 101),
      );

      final blood = repo.blood().single;
      expect(blood.glucose, 90);
      expect(blood.ketones, 1.4);

      final body = repo.body().single;
      expect(body.waistCm, 88);
      expect(body.chestCm, 101);
      expect(body.hipsCm, isNull);
    });

    test('notes keep the link to their fast', () async {
      final fastId = await db
          .into(db.fasts)
          .insert(FastsCompanion.insert(uid: 'f1', start: DateTime(2026, 3, 1)));
      await repo.addNote(
        NoteEntry(
          uid: 'n1',
          date: DateTime(2026, 3, 1, 10),
          text: 'linked',
          fastId: fastId,
        ),
      );

      expect(repo.notes().single.text, 'linked');
      expect(repo.notes().single.fastId, fastId);
    });
  });
}
