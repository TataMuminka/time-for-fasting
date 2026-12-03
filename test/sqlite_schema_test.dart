import 'package:czas_na_post/data/db/app_database.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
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

  test('schema exposes all eleven tables', () {
    expect(db.allTables.length, 11);
    expect(db.schemaVersion, 1);
  });

  test('a fast round trips with its times and optional fields', () async {
    final start = DateTime(2026, 3, 10, 18, 30);
    final id = await db
        .into(db.fasts)
        .insert(
          FastsCompanion.insert(
            uid: 'fast-1',
            start: start,
            targetHours: const Value(18),
            planName: const Value('18:6'),
            rating: const Value(4),
          ),
        );

    final stored = await (db.select(db.fasts)..where((t) => t.id.equals(id)))
        .getSingle();

    expect(stored.uid, 'fast-1');
    expect(stored.targetHours, 18);
    expect(stored.planName, '18:6');
    expect(stored.rating, 4);
    expect(stored.end, isNull);
    expect(stored.start.difference(start).inSeconds.abs(), lessThan(1));
  });

  test('uid is unique', () async {
    Future<int> insert(String uid) => db
        .into(db.fasts)
        .insert(FastsCompanion.insert(uid: uid, start: DateTime(2026, 1, 1)));

    await insert('same');
    await expectLater(insert('same'), throwsA(isA<SqliteException>()));
    expect(await db.select(db.fasts).get(), hasLength(1));
  });

  test('active fasts can be queried and ordered like the repository does', () async {
    await db.into(db.fasts).insert(
      FastsCompanion.insert(
        uid: 'old',
        start: DateTime(2026, 3, 1, 8),
        end: Value(DateTime(2026, 3, 1, 20)),
      ),
    );
    await db.into(db.fasts).insert(
      FastsCompanion.insert(uid: 'a', start: DateTime(2026, 3, 2, 8)),
    );
    await db.into(db.fasts).insert(
      FastsCompanion.insert(uid: 'b', start: DateTime(2026, 3, 3, 8)),
    );

    final active =
        await (db.select(db.fasts)
              ..where((t) => t.end.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.start)]))
            .get();

    expect(active.map((row) => row.uid), ['b', 'a']);
  });

  test('plan, weight, blood, note, config and feedback store their values', () async {
    await db.into(db.plans).insert(
      PlansCompanion.insert(
        uid: 'plan-1',
        name: '16:8',
        startDate: DateTime(2026, 3, 1),
        daysJson: '[]',
        isActive: const Value(true),
        eatHours: const Value(8),
      ),
    );
    await db.into(db.weightEntries).insert(
      WeightEntriesCompanion.insert(
        uid: 'w1',
        date: DateTime(2026, 3, 1, 7),
        value: 71.4,
      ),
    );
    await db.into(db.bloodEntries).insert(
      BloodEntriesCompanion.insert(
        uid: 'b1',
        date: DateTime(2026, 3, 1, 9),
        glucose: const Value(90),
        ketones: const Value(0.8),
      ),
    );
    final fastId = await db
        .into(db.fasts)
        .insert(FastsCompanion.insert(uid: 'f1', start: DateTime(2026, 3, 1)));
    await db.into(db.noteEntries).insert(
      NoteEntriesCompanion.insert(
        uid: 'n1',
        date: DateTime(2026, 3, 1, 10),
        content: 'felt fine',
        fastId: Value(fastId),
      ),
    );
    await db.into(db.configEntries).insert(
      ConfigEntriesCompanion.insert(configKey: 'locale', value: 'pl'),
    );
    await db.into(db.feedbackEntries).insert(
      FeedbackEntriesCompanion.insert(
        uid: 'fb1',
        rating: 5,
        content: 'good',
        createdAt: Value(DateTime(2026, 3, 1)),
      ),
    );

    expect((await db.select(db.plans).getSingle()).name, '16:8');
    expect((await db.select(db.weightEntries).getSingle()).value, 71.4);
    final blood = await db.select(db.bloodEntries).getSingle();
    expect(blood.glucose, 90);
    expect(blood.ketones, 0.8);
    final note = await db.select(db.noteEntries).getSingle();
    expect(note.content, 'felt fine');
    expect(note.fastId, fastId);
    expect((await db.select(db.configEntries).getSingle()).configKey, 'locale');
    expect((await db.select(db.feedbackEntries).getSingle()).content, 'good');
  });

  test('updating and deleting a row keeps a single record', () async {
    final id = await db
        .into(db.fasts)
        .insert(FastsCompanion.insert(uid: 'edit', start: DateTime(2026, 2, 1)));

    await (db.update(db.fasts)..where((t) => t.id.equals(id))).write(
      const FastsCompanion(rating: Value(5), targetHours: Value(20)),
    );

    expect(await db.select(db.fasts).get(), hasLength(1));
    final updated = await db.select(db.fasts).getSingle();
    expect(updated.rating, 5);
    expect(updated.targetHours, 20);

    await (db.delete(db.fasts)..where((t) => t.id.equals(id))).go();
    expect(await db.select(db.fasts).get(), isEmpty);
  });
}
