import 'package:drift/drift.dart';

import '../models/models.dart';
import 'app_database.dart';

/// Conversions between SQLite rows and the domain models.
///
/// Two columns are renamed on purpose: `NoteEntry.text` is stored as `content`
/// and `ConfigEntry.key` as `configKey`, because a getter with those names
/// shadows `Table.text()` and `Table.key()` and breaks the drift generator.

// --------------------------------------------------------------------------
// Fast
// --------------------------------------------------------------------------

Fast fastFromRow(FastRow row) => Fast(
  id: row.id,
  uid: row.uid,
  start: row.start,
  end: row.end,
  targetHours: row.targetHours,
  targetMinutes: row.targetMinutes,
  planName: row.planName,
  note: row.note,
  rating: row.rating,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
);

FastsCompanion fastInsert(Fast entry) => FastsCompanion.insert(
  uid: entry.uid,
  start: entry.start,
  end: Value(entry.end),
  targetHours: Value(entry.targetHours),
  targetMinutes: Value(entry.targetMinutes),
  planName: Value(entry.planName),
  note: Value(entry.note),
  rating: Value(entry.rating),
  createdAt: Value(entry.createdAt),
  updatedAt: Value(entry.updatedAt),
  deletedAt: Value(entry.deletedAt),
);

FastsCompanion fastUpdate(Fast entry) => FastsCompanion(
  uid: Value(entry.uid),
  start: Value(entry.start),
  end: Value(entry.end),
  targetHours: Value(entry.targetHours),
  targetMinutes: Value(entry.targetMinutes),
  planName: Value(entry.planName),
  note: Value(entry.note),
  rating: Value(entry.rating),
  createdAt: Value(entry.createdAt),
  updatedAt: Value(entry.updatedAt),
  deletedAt: Value(entry.deletedAt),
);

// --------------------------------------------------------------------------
// Plan and PlanTemplate
// --------------------------------------------------------------------------

Plan planFromRow(PlanRow row) => Plan(
  id: row.id,
  uid: row.uid,
  name: row.name,
  weeks: row.weeks,
  startDate: row.startDate,
  daysJson: row.daysJson,
  isActive: row.isActive,
  loopEnabled: row.loopEnabled,
  eatHours: row.eatHours,
  cyclePhase: row.cyclePhase,
  cyclePhaseStartedAt: row.cyclePhaseStartedAt,
  cycleNextAt: row.cycleNextAt,
  createdAt: row.createdAt,
);

PlansCompanion planInsert(Plan entry) => PlansCompanion.insert(
  uid: entry.uid,
  name: entry.name,
  startDate: entry.startDate,
  daysJson: entry.daysJson,
  weeks: Value(entry.weeks),
  isActive: Value(entry.isActive),
  loopEnabled: Value(entry.loopEnabled),
  eatHours: Value(entry.eatHours),
  cyclePhase: Value(entry.cyclePhase),
  cyclePhaseStartedAt: Value(entry.cyclePhaseStartedAt),
  cycleNextAt: Value(entry.cycleNextAt),
  createdAt: Value(entry.createdAt),
);

PlansCompanion planUpdate(Plan entry) => PlansCompanion(
  uid: Value(entry.uid),
  name: Value(entry.name),
  weeks: Value(entry.weeks),
  startDate: Value(entry.startDate),
  daysJson: Value(entry.daysJson),
  isActive: Value(entry.isActive),
  loopEnabled: Value(entry.loopEnabled),
  eatHours: Value(entry.eatHours),
  cyclePhase: Value(entry.cyclePhase),
  cyclePhaseStartedAt: Value(entry.cyclePhaseStartedAt),
  cycleNextAt: Value(entry.cycleNextAt),
  createdAt: Value(entry.createdAt),
);

PlanTemplate planTemplateFromRow(PlanTemplateRow row) => PlanTemplate(
  id: row.id,
  uid: row.uid,
  name: row.name,
  weeks: row.weeks,
  daysJson: row.daysJson,
  fastingHours: row.fastingHours,
  eatHours: row.eatHours,
  description: row.description,
  isLoopEnabled: row.isLoopEnabled,
  createdAt: row.createdAt,
);

PlanTemplatesCompanion planTemplateInsert(PlanTemplate entry) =>
    PlanTemplatesCompanion.insert(
      uid: entry.uid,
      name: entry.name,
      daysJson: entry.daysJson,
      weeks: Value(entry.weeks),
      fastingHours: Value(entry.fastingHours),
      eatHours: Value(entry.eatHours),
      description: Value(entry.description),
      isLoopEnabled: Value(entry.isLoopEnabled),
      createdAt: Value(entry.createdAt),
    );

PlanTemplatesCompanion planTemplateUpdate(PlanTemplate entry) =>
    PlanTemplatesCompanion(
      uid: Value(entry.uid),
      name: Value(entry.name),
      weeks: Value(entry.weeks),
      daysJson: Value(entry.daysJson),
      fastingHours: Value(entry.fastingHours),
      eatHours: Value(entry.eatHours),
      description: Value(entry.description),
      isLoopEnabled: Value(entry.isLoopEnabled),
      createdAt: Value(entry.createdAt),
    );

// --------------------------------------------------------------------------
// Tracking entries
// --------------------------------------------------------------------------

WeightEntry weightFromRow(WeightRow row) => WeightEntry(
  id: row.id,
  uid: row.uid,
  date: row.date,
  value: row.value,
  unit: row.unit,
  source: row.source,
  note: row.note,
);

WeightEntriesCompanion weightInsert(WeightEntry entry) =>
    WeightEntriesCompanion.insert(
      uid: entry.uid,
      date: entry.date,
      value: entry.value,
      unit: Value(entry.unit),
      source: Value(entry.source),
      note: Value(entry.note),
    );

WaterEntry waterFromRow(WaterRow row) =>
    WaterEntry(id: row.id, uid: row.uid, date: row.date, amountMl: row.amountMl);

WaterEntriesCompanion waterInsert(WaterEntry entry) =>
    WaterEntriesCompanion.insert(
      uid: entry.uid,
      date: entry.date,
      amountMl: entry.amountMl,
    );

ElectrolyteEntry electrolyteFromRow(ElectrolyteRow row) => ElectrolyteEntry(
  id: row.id,
  uid: row.uid,
  date: row.date,
  sodiumMg: row.sodiumMg,
  potassiumMg: row.potassiumMg,
  magnesiumMg: row.magnesiumMg,
);

ElectrolyteEntriesCompanion electrolyteInsert(ElectrolyteEntry entry) =>
    ElectrolyteEntriesCompanion.insert(
      uid: entry.uid,
      date: entry.date,
      sodiumMg: Value(entry.sodiumMg),
      potassiumMg: Value(entry.potassiumMg),
      magnesiumMg: Value(entry.magnesiumMg),
    );

BloodEntry bloodFromRow(BloodRow row) => BloodEntry(
  id: row.id,
  uid: row.uid,
  date: row.date,
  glucose: row.glucose,
  ketones: row.ketones,
  unit: row.unit,
);

BloodEntriesCompanion bloodInsert(BloodEntry entry) =>
    BloodEntriesCompanion.insert(
      uid: entry.uid,
      date: entry.date,
      glucose: Value(entry.glucose),
      ketones: Value(entry.ketones),
      unit: Value(entry.unit),
    );

BodyEntry bodyFromRow(BodyRow row) => BodyEntry(
  id: row.id,
  uid: row.uid,
  date: row.date,
  waistCm: row.waistCm,
  hipsCm: row.hipsCm,
  chestCm: row.chestCm,
  thighCm: row.thighCm,
);

BodyEntriesCompanion bodyInsert(BodyEntry entry) =>
    BodyEntriesCompanion.insert(
      uid: entry.uid,
      date: entry.date,
      waistCm: Value(entry.waistCm),
      hipsCm: Value(entry.hipsCm),
      chestCm: Value(entry.chestCm),
      thighCm: Value(entry.thighCm),
    );

NoteEntry noteFromRow(NoteRow row) => NoteEntry(
  id: row.id,
  uid: row.uid,
  date: row.date,
  text: row.content,
  fastId: row.fastId,
);

NoteEntriesCompanion noteInsert(NoteEntry entry) =>
    NoteEntriesCompanion.insert(
      uid: entry.uid,
      date: entry.date,
      content: entry.text,
      fastId: Value(entry.fastId),
    );

// --------------------------------------------------------------------------
// Config and feedback
// --------------------------------------------------------------------------

ConfigEntry configFromRow(ConfigRow row) =>
    ConfigEntry(id: row.id, key: row.configKey, value: row.value);

ConfigEntriesCompanion configInsert(ConfigEntry entry) =>
    ConfigEntriesCompanion.insert(configKey: entry.key, value: entry.value);

FeedbackEntry feedbackFromRow(FeedbackRow row) => FeedbackEntry(
  id: row.id,
  uid: row.uid,
  rating: row.rating,
  text: row.content,
  createdAt: row.createdAt,
);

FeedbackEntriesCompanion feedbackInsert(FeedbackEntry entry) =>
    FeedbackEntriesCompanion.insert(
      uid: entry.uid,
      rating: entry.rating,
      content: entry.text,
      createdAt: Value(entry.createdAt),
    );
