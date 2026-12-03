import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';
import 'app_database.dart';
import 'mappers.dart';

/// SQLite-backed repositories.
///
/// Reads stay synchronous because controllers and widgets read them from
/// getters. Each repository keeps an in-memory snapshot loaded by [load] and
/// refreshed after every write, so the public API matches the previous
/// previous storage layer.
const _uuid = Uuid();

class FastRepository {
  FastRepository(this._db);

  final AppDatabase _db;
  List<Fast> _history = const [];

  Future<void> load() async {
    final rows = await (_db.select(_db.fasts)
          ..orderBy([(row) => OrderingTerm.desc(row.start)]))
        .get();
    _history = rows.map(fastFromRow).toList(growable: false);
  }

  List<Fast> history() => List<Fast>.unmodifiable(_history);

  List<Fast> activeAll() {
    final items = _history.where((fast) => fast.end == null).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    return items;
  }

  Fast? active() => activeAll().firstOrNull;

  int count() => _history.length;

  Future<void> closeStaleActive({required int keepId}) async {
    final now = DateTime.now();
    for (final fast in activeAll()) {
      if (fast.id == keepId) continue;
      final plannedEnd = fast.start.add(fast.targetDuration);
      fast.end = plannedEnd.isAfter(now) ? now : plannedEnd;
      fast.updatedAt = now;
      await _write(fast);
    }
    await load();
  }

  Future<Fast> start({
    int targetHours = 16,
    int? targetMinutes,
    String? planName,
    DateTime? start,
    String? note,
  }) async {
    final fast = Fast(
      uid: _uuid.v4(),
      start: start ?? DateTime.now(),
      targetHours: targetHours,
      targetMinutes: targetMinutes,
      planName: planName,
      note: note,
    );
    fast.id = await _db.into(_db.fasts).insert(fastInsert(fast));
    await load();
    return fast;
  }

  Future<void> update(Fast fast) async {
    fast.updatedAt = DateTime.now();
    await _write(fast);
    await load();
  }

  Future<void> stop(Fast fast) async {
    fast.end = DateTime.now();
    await update(fast);
  }

  Future<void> delete(Fast fast) async {
    await (_db.delete(_db.fasts)..where((row) => row.id.equals(fast.id))).go();
    await load();
  }

  Future<void> _write(Fast fast) => (_db.update(
    _db.fasts,
  )..where((row) => row.id.equals(fast.id))).write(fastUpdate(fast));
}

class PlanRepository {
  PlanRepository(this._db);

  final AppDatabase _db;
  List<Plan> _plans = const [];

  Future<void> load() async {
    final rows = await (_db.select(_db.plans)
          ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
        .get();
    _plans = rows.map(planFromRow).toList(growable: false);
  }

  List<Plan> all() => List<Plan>.unmodifiable(_plans);

  Plan? active() => _plans.firstWhereOrNull((plan) => plan.isActive);

  Future<void> save(Plan plan) async {
    if (plan.id == 0) {
      plan.id = await _db.into(_db.plans).insert(planInsert(plan));
    } else {
      await (_db.update(_db.plans)..where((row) => row.id.equals(plan.id)))
          .write(planUpdate(plan));
    }
    await load();
  }

  Future<void> deactivateAll() async {
    for (final plan in _plans.where((plan) => plan.isActive).toList()) {
      plan.isActive = false;
      await (_db.update(_db.plans)..where((row) => row.id.equals(plan.id)))
          .write(planUpdate(plan));
    }
    await load();
  }
}

class PlanTemplateRepository {
  PlanTemplateRepository(this._db);

  final AppDatabase _db;
  List<PlanTemplate> _templates = const [];

  Future<void> load() async {
    final rows = await (_db.select(_db.planTemplates)
          ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
        .get();
    _templates = rows.map(planTemplateFromRow).toList(growable: false);
  }

  List<PlanTemplate> all() => List<PlanTemplate>.unmodifiable(_templates);

  Future<void> save(PlanTemplate template) async {
    if (template.id == 0) {
      template.id = await _db
          .into(_db.planTemplates)
          .insert(planTemplateInsert(template));
    } else {
      await (_db.update(
        _db.planTemplates,
      )..where((row) => row.id.equals(template.id))).write(
        planTemplateUpdate(template),
      );
    }
    await load();
  }

  Future<void> delete(PlanTemplate template) async {
    await (_db.delete(
      _db.planTemplates,
    )..where((row) => row.id.equals(template.id))).go();
    await load();
  }
}

class TrackingRepository {
  TrackingRepository(this._db);

  final AppDatabase _db;

  List<WeightEntry> _weights = const [];
  List<WaterEntry> _water = const [];
  List<ElectrolyteEntry> _electrolytes = const [];
  List<BloodEntry> _blood = const [];
  List<BodyEntry> _body = const [];
  List<NoteEntry> _notes = const [];

  Future<void> load() async {
    _weights = await _loadWeights();
    _water = await _loadWater();
    _electrolytes = await _loadElectrolytes();
    _blood = await _loadBlood();
    _body = await _loadBody();
    _notes = await _loadNotes();
  }

  List<WeightEntry> weights() => List<WeightEntry>.unmodifiable(_weights);
  List<WaterEntry> water() => List<WaterEntry>.unmodifiable(_water);
  List<ElectrolyteEntry> electrolytes() =>
      List<ElectrolyteEntry>.unmodifiable(_electrolytes);
  List<BloodEntry> blood() => List<BloodEntry>.unmodifiable(_blood);
  List<BodyEntry> body() => List<BodyEntry>.unmodifiable(_body);
  List<NoteEntry> notes() => List<NoteEntry>.unmodifiable(_notes);

  int waterTodayMl() {
    final now = DateTime.now();
    return _water
        .where(
          (entry) =>
              entry.date.year == now.year &&
              entry.date.month == now.month &&
              entry.date.day == now.day,
        )
        .fold(0, (sum, entry) => sum + entry.amountMl);
  }

  Future<void> addWeight(WeightEntry entry) async {
    entry.id = await _db.into(_db.weightEntries).insert(weightInsert(entry));
    _weights = await _loadWeights();
  }

  Future<void> addWater(WaterEntry entry) async {
    entry.id = await _db.into(_db.waterEntries).insert(waterInsert(entry));
    _water = await _loadWater();
  }

  Future<void> addElectrolyte(ElectrolyteEntry entry) async {
    entry.id = await _db
        .into(_db.electrolyteEntries)
        .insert(electrolyteInsert(entry));
    _electrolytes = await _loadElectrolytes();
  }

  Future<void> addBlood(BloodEntry entry) async {
    entry.id = await _db.into(_db.bloodEntries).insert(bloodInsert(entry));
    _blood = await _loadBlood();
  }

  Future<void> addBody(BodyEntry entry) async {
    entry.id = await _db.into(_db.bodyEntries).insert(bodyInsert(entry));
    _body = await _loadBody();
  }

  Future<void> addNote(NoteEntry entry) async {
    entry.id = await _db.into(_db.noteEntries).insert(noteInsert(entry));
    _notes = await _loadNotes();
  }

  Future<void> deleteWeight(WeightEntry entry) async {
    await (_db.delete(
      _db.weightEntries,
    )..where((row) => row.id.equals(entry.id))).go();
    _weights = await _loadWeights();
  }

  Future<void> deleteWater(WaterEntry entry) async {
    await (_db.delete(
      _db.waterEntries,
    )..where((row) => row.id.equals(entry.id))).go();
    _water = await _loadWater();
  }

  Future<void> deleteElectrolyte(ElectrolyteEntry entry) async {
    await (_db.delete(
      _db.electrolyteEntries,
    )..where((row) => row.id.equals(entry.id))).go();
    _electrolytes = await _loadElectrolytes();
  }

  Future<void> deleteBlood(BloodEntry entry) async {
    await (_db.delete(
      _db.bloodEntries,
    )..where((row) => row.id.equals(entry.id))).go();
    _blood = await _loadBlood();
  }

  Future<void> deleteBody(BodyEntry entry) async {
    await (_db.delete(
      _db.bodyEntries,
    )..where((row) => row.id.equals(entry.id))).go();
    _body = await _loadBody();
  }

  Future<void> deleteNote(NoteEntry entry) async {
    await (_db.delete(
      _db.noteEntries,
    )..where((row) => row.id.equals(entry.id))).go();
    _notes = await _loadNotes();
  }

  Future<List<WeightEntry>> _loadWeights() async {
    final rows = await (_db.select(_db.weightEntries)
          ..orderBy([(row) => OrderingTerm.desc(row.date)]))
        .get();
    return rows.map(weightFromRow).toList(growable: false);
  }

  Future<List<WaterEntry>> _loadWater() async {
    final rows = await (_db.select(_db.waterEntries)
          ..orderBy([(row) => OrderingTerm.desc(row.date)]))
        .get();
    return rows.map(waterFromRow).toList(growable: false);
  }

  Future<List<ElectrolyteEntry>> _loadElectrolytes() async {
    final rows = await (_db.select(_db.electrolyteEntries)
          ..orderBy([(row) => OrderingTerm.desc(row.date)]))
        .get();
    return rows.map(electrolyteFromRow).toList(growable: false);
  }

  Future<List<BloodEntry>> _loadBlood() async {
    final rows = await (_db.select(_db.bloodEntries)
          ..orderBy([(row) => OrderingTerm.desc(row.date)]))
        .get();
    return rows.map(bloodFromRow).toList(growable: false);
  }

  Future<List<BodyEntry>> _loadBody() async {
    final rows = await (_db.select(_db.bodyEntries)
          ..orderBy([(row) => OrderingTerm.desc(row.date)]))
        .get();
    return rows.map(bodyFromRow).toList(growable: false);
  }

  Future<List<NoteEntry>> _loadNotes() async {
    final rows = await (_db.select(_db.noteEntries)
          ..orderBy([(row) => OrderingTerm.desc(row.date)]))
        .get();
    return rows.map(noteFromRow).toList(growable: false);
  }
}
