import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// SQLite schema for the application data.
///
/// Column names avoid identifiers that shadow column builders on `Table`
/// (`text`, `key`), because such a getter turns `text()` into a function call
/// that drift cannot parse. Repositories map rows to the domain models.
/// Identifiers are database-generated; the stable cross-device key stays `uid`.
@DataClassName('FastRow')
class Fasts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  DateTimeColumn get start => dateTime()();
  DateTimeColumn get end => dateTime().nullable()();
  IntColumn get targetHours => integer().withDefault(const Constant(16))();
  IntColumn get targetMinutes => integer().nullable()();
  TextColumn get planName => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get rating => integer().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

@DataClassName('PlanRow')
class Plans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  TextColumn get name => text()();
  IntColumn get weeks => integer().withDefault(const Constant(1))();
  DateTimeColumn get startDate => dateTime()();
  TextColumn get daysJson => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  BoolColumn get loopEnabled => boolean().nullable()();
  IntColumn get eatHours => integer().nullable()();
  TextColumn get cyclePhase => text().nullable()();
  DateTimeColumn get cyclePhaseStartedAt => dateTime().nullable()();
  DateTimeColumn get cycleNextAt => dateTime().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(DateTime.now)();
}

@DataClassName('PlanTemplateRow')
class PlanTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  TextColumn get name => text()();
  IntColumn get weeks => integer().withDefault(const Constant(1))();
  TextColumn get daysJson => text()();
  IntColumn get fastingHours => integer().nullable()();
  IntColumn get eatHours => integer().nullable()();
  TextColumn get description => text().nullable()();
  BoolColumn get isLoopEnabled => boolean().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(DateTime.now)();
}

@DataClassName('WeightRow')
class WeightEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  DateTimeColumn get date => dateTime()();
  RealColumn get value => real()();
  TextColumn get unit => text().withDefault(const Constant('kg'))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get note => text().nullable()();
}

@DataClassName('WaterRow')
class WaterEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  DateTimeColumn get date => dateTime()();
  IntColumn get amountMl => integer()();
}

@DataClassName('ElectrolyteRow')
class ElectrolyteEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  DateTimeColumn get date => dateTime()();
  IntColumn get sodiumMg => integer().withDefault(const Constant(0))();
  IntColumn get potassiumMg => integer().withDefault(const Constant(0))();
  IntColumn get magnesiumMg => integer().withDefault(const Constant(0))();
}

@DataClassName('BloodRow')
class BloodEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  DateTimeColumn get date => dateTime()();
  RealColumn get glucose => real().nullable()();
  RealColumn get ketones => real().nullable()();
  TextColumn get unit => text().withDefault(const Constant('mg/dL'))();
}

@DataClassName('BodyRow')
class BodyEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  DateTimeColumn get date => dateTime()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get hipsCm => real().nullable()();
  RealColumn get chestCm => real().nullable()();
  RealColumn get thighCm => real().nullable()();
}

@DataClassName('NoteRow')
class NoteEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  DateTimeColumn get date => dateTime()();
  TextColumn get content => text()();
  IntColumn get fastId => integer().nullable()();
}

@DataClassName('ConfigRow')
class ConfigEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get configKey => text().unique()();
  TextColumn get value => text()();
}

@DataClassName('FeedbackRow')
class FeedbackEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uid => text().unique()();
  IntColumn get rating => integer()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(DateTime.now)();
}

@DriftDatabase(
  tables: [
    Fasts,
    Plans,
    PlanTemplates,
    WeightEntries,
    WaterEntries,
    ElectrolyteEntries,
    BloodEntries,
    BodyEntries,
    NoteEntries,
    ConfigEntries,
    FeedbackEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}
