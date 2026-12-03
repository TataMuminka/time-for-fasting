import 'dart:convert';

import 'package:czas_na_post/data/db/app_database.dart';
import 'package:czas_na_post/data/db/mappers.dart';
import 'package:czas_na_post/data/db/repositories.dart';
import 'package:czas_na_post/data/models/models.dart';
import 'package:czas_na_post/data/repositories/settings_repository.dart';
import 'package:czas_na_post/data/services/backup_service.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _freshPrefs([
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Several in-memory databases coexist in these tests on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late SettingsRepository settings;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    settings = SettingsRepository(await _freshPrefs());
  });

  tearDown(() async {
    await db.close();
  });

  test('export and import preserve records and settings', () async {
    final start = DateTime(2026, 3, 10, 18, 30);
    await db.into(db.fasts).insert(
      fastInsert(
        Fast(
          uid: 'fast-1',
          start: start,
          end: start.add(const Duration(hours: 16)),
          targetHours: 16,
          planName: '16:8',
          rating: 5,
          note: 'great',
        ),
      ),
    );
    await db.into(db.plans).insert(
      planInsert(
        Plan(
          uid: 'plan-1',
          name: '16:8',
          startDate: start,
          daysJson: '[]',
          isActive: true,
        ),
      ),
    );
    await db.into(db.weightEntries).insert(
      weightInsert(WeightEntry(uid: 'w1', date: start, value: 72.4)),
    );
    await db.into(db.bloodEntries).insert(
      bloodInsert(BloodEntry(uid: 'b1', date: start, glucose: 90)),
    );
    await db.into(db.noteEntries).insert(
      noteInsert(NoteEntry(uid: 'n1', date: start, text: 'note')),
    );
    await settings.setLocale('de');
    await settings.setThemeMode('light');

    final payload = jsonEncode(await BackupService(db, settings).buildBackup());

    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    final summary = await BackupService(
      target,
      settings,
    ).importBytes(utf8.encode(payload));

    expect(summary.fasts, 1);
    expect(summary.plans, 1);
    expect(summary.weights, 1);
    expect(summary.blood, 1);
    expect(summary.notes, 1);
    expect(summary.total, 5);

    final restored = (await target.select(target.fasts).get()).single;
    expect(restored.uid, 'fast-1');
    expect(restored.rating, 5);
    expect(restored.note, 'great');
    expect(restored.start.difference(start).inSeconds.abs(), lessThan(1));
    expect((await target.select(target.plans).get()).single.isActive, isTrue);
    expect((await target.select(target.weightEntries).get()).single.value, 72.4);
    expect((await target.select(target.bloodEntries).get()).single.glucose, 90);
    expect((await target.select(target.noteEntries).get()).single.content, 'note');

    expect(settings.locale, 'de');
    expect(settings.themeMode, 'light');
  });

  test('restores records whose ids are above a fresh store sequence', () async {
    // Reproduces the defect found in the ObjectBox importer: reusing ids from
    // the file made a restore into a fresh database fail.
    for (var i = 0; i < 3; i++) {
      await db.into(db.fasts).insert(
        fastInsert(Fast(uid: 'deleted-$i', start: DateTime(2025, 12, i + 1))),
      );
    }
    await db.delete(db.fasts).go();

    final kept = Fast(uid: 'kept', start: DateTime(2026, 1, 5, 8));
    kept.id = await db.into(db.fasts).insert(fastInsert(kept));
    expect(kept.id, greaterThan(1));
    await db.into(db.noteEntries).insert(
      noteInsert(
        NoteEntry(
          uid: 'note-1',
          date: DateTime(2026, 1, 5, 9),
          text: 'attached',
          fastId: kept.id,
        ),
      ),
    );

    final payload = jsonEncode(await BackupService(db, settings).buildBackup());
    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);

    await BackupService(target, settings).importBytes(utf8.encode(payload));

    final restoredFast = (await target.select(target.fasts).get()).single;
    final restoredNote = (await target.select(target.noteEntries).get()).single;
    expect(restoredFast.uid, 'kept');
    expect(restoredNote.content, 'attached');
    expect(restoredNote.fastId, restoredFast.id);
  });

  test('import replaces existing data instead of merging it', () async {
    await db
        .into(db.fasts)
        .insert(fastInsert(Fast(uid: 'only', start: DateTime(2026, 1, 1))));
    final payload = jsonEncode(await BackupService(db, settings).buildBackup());

    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    await target
        .into(target.fasts)
        .insert(fastInsert(Fast(uid: 'old-1', start: DateTime(2025, 12, 1))));
    await target
        .into(target.fasts)
        .insert(fastInsert(Fast(uid: 'old-2', start: DateTime(2025, 12, 2))));

    await BackupService(target, settings).importBytes(utf8.encode(payload));

    final rows = await target.select(target.fasts).get();
    expect(rows, hasLength(1));
    expect(rows.single.uid, 'only');
  });

  test('repositories only see imported data after load()', () async {
    // Regression: the import used to refresh controllers while repositories
    // still held the snapshot from startup, so restored rows stayed invisible
    // until the next launch.
    await db
        .into(db.fasts)
        .insert(fastInsert(Fast(uid: 'source', start: DateTime(2026, 1, 1))));
    final payload = jsonEncode(await BackupService(db, settings).buildBackup());

    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    final repo = FastRepository(target);
    await repo.load();
    expect(repo.history(), isEmpty);

    await BackupService(target, settings).importBytes(utf8.encode(payload));

    expect(
      repo.history(),
      isEmpty,
      reason: 'the snapshot is refreshed by load(), not by the import',
    );

    await repo.load();
    expect(repo.history().single.uid, 'source');
  });

  test('exports bytes under a predictable file name', () async {
    // Saving through the system dialog must not require sharing the file.
    final service = BackupService(db, settings);
    final bytes = await service.buildBackupBytes();
    final decoded = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

    expect(decoded['format'], BackupService.format);
    expect(
      service.suggestedFileName(DateTime(2026, 5, 1, 9, 7)),
      'Czas-na-Post-backup-20260501-0907.json',
    );
  });

  test('accepts a minimal backup without optional sections', () async {
    final payload = jsonEncode({
      'format': BackupService.format,
      'version': 1,
      'data': <String, dynamic>{},
    });

    final summary = await BackupService(
      db,
      settings,
    ).importBytes(utf8.encode(payload));

    expect(summary.total, 0);
    expect(await db.select(db.fasts).get(), isEmpty);
  });

  test('rejects malformed, foreign and future backups', () async {
    final service = BackupService(db, settings);

    await expectLater(
      service.importBytes(utf8.encode('not json')),
      throwsA(isA<BackupException>()),
    );
    await expectLater(
      service.importBytes(const [0xff, 0xfe, 0xff]),
      throwsA(isA<BackupException>()),
    );
    await expectLater(
      service.importBytes(
        utf8.encode(jsonEncode({'format': 'other', 'version': 1, 'data': {}})),
      ),
      throwsA(isA<BackupException>()),
    );
    await expectLater(
      service.importBytes(
        utf8.encode(
          jsonEncode({
            'format': BackupService.format,
            'version': 99,
            'data': {},
          }),
        ),
      ),
      throwsA(isA<BackupException>()),
    );
  });

  test('rejects records with an empty or repeated uid', () async {
    // A raw SQLite constraint error would tell the user nothing useful.
    String payload(List<Map<String, dynamic>> fasts) => jsonEncode({
      'format': BackupService.format,
      'version': 1,
      'data': {'fasts': fasts},
    });

    final empty = payload([
      {'uid': '', 'start': '2026-01-01T08:00:00.000'},
    ]);
    final repeated = payload([
      {'uid': 'same', 'start': '2026-01-01T08:00:00.000'},
      {'uid': 'same', 'start': '2026-01-02T08:00:00.000'},
    ]);

    await expectLater(
      BackupService(db, settings).importBytes(utf8.encode(empty)),
      throwsA(
        isA<BackupException>().having(
          (error) => error.message,
          'message',
          contains('uszkodzony'),
        ),
      ),
    );
    await expectLater(
      BackupService(db, settings).importBytes(utf8.encode(repeated)),
      throwsA(isA<BackupException>()),
    );
    expect(await db.select(db.fasts).get(), isEmpty);
  });

  test('rejects files above the size limit', () async {
    final tooBig = List<int>.filled(BackupService.maxFileBytes + 1, 0);

    await expectLater(
      BackupService(db, settings).importBytes(tooBig),
      throwsA(isA<BackupException>()),
    );
  });
}
