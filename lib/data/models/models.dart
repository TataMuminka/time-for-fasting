/// A single fasting session.
class Fast {
  int id;

  String uid;

  DateTime start;
  DateTime? end;
  int targetHours;
  int? targetMinutes;
  String? planName;
  String? note;
  int? rating;
  DateTime createdAt;
  DateTime updatedAt;
  DateTime? deletedAt;

  Fast({
    this.id = 0,
    required this.uid,
    required this.start,
    this.end,
    this.targetHours = 16,
    this.targetMinutes,
    this.planName,
    this.note,
    this.rating,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  bool get isActive => end == null;

  Duration get duration => (end ?? DateTime.now()).difference(start);

  int get plannedMinutes => targetMinutes ?? targetHours * 60;

  Duration get targetDuration => Duration(minutes: plannedMinutes);

  double get progress {
    if (plannedMinutes <= 0) return 0;
    final value = duration.inMinutes / plannedMinutes;
    return value.clamp(0.0, 1.25).toDouble();
  }

  Fast copyWith({
    int? id,
    String? uid,
    DateTime? start,
    DateTime? end,
    bool clearEnd = false,
    int? targetHours,
    int? targetMinutes,
    String? planName,
    String? note,
    int? rating,
    bool clearRating = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Fast(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      start: start ?? this.start,
      end: clearEnd ? null : (end ?? this.end),
      targetHours: targetHours ?? this.targetHours,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      planName: planName ?? this.planName,
      note: note ?? this.note,
      rating: clearRating ? null : (rating ?? this.rating),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}

/// A weekly plan. `daysJson` keeps the scaffold flexible; the design
/// has a richer `DayObject` model.
class Plan {
  int id;

  String uid;

  String name;
  int weeks;
  DateTime startDate;
  String daysJson;
  bool isActive;
  bool? loopEnabled;
  int? eatHours;
  String? cyclePhase;
  DateTime? cyclePhaseStartedAt;
  DateTime? cycleNextAt;
  DateTime createdAt;

  Plan({
    this.id = 0,
    required this.uid,
    required this.name,
    this.weeks = 1,
    required this.startDate,
    required this.daysJson,
    this.isActive = false,
    this.loopEnabled,
    this.eatHours,
    this.cyclePhase,
    this.cyclePhaseStartedAt,
    this.cycleNextAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class PlanTemplate {
  int id;

  String uid;

  String name;
  int weeks;
  String daysJson;
  int? fastingHours;
  int? eatHours;
  String? description;
  bool? isLoopEnabled;
  DateTime createdAt;

  PlanTemplate({
    this.id = 0,
    required this.uid,
    required this.name,
    this.weeks = 1,
    required this.daysJson,
    this.fastingHours,
    this.eatHours,
    this.description,
    this.isLoopEnabled,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class WeightEntry {
  int id;

  String uid;

  DateTime date;
  double value;
  String unit;
  String source;
  String? note;

  WeightEntry({
    this.id = 0,
    required this.uid,
    required this.date,
    required this.value,
    this.unit = 'kg',
    this.source = 'manual',
    this.note,
  });
}

class WaterEntry {
  int id;

  String uid;

  DateTime date;
  int amountMl;

  WaterEntry({
    this.id = 0,
    required this.uid,
    required this.date,
    required this.amountMl,
  });
}

class ElectrolyteEntry {
  int id;

  String uid;

  DateTime date;
  int sodiumMg;
  int potassiumMg;
  int magnesiumMg;

  ElectrolyteEntry({
    this.id = 0,
    required this.uid,
    required this.date,
    this.sodiumMg = 0,
    this.potassiumMg = 0,
    this.magnesiumMg = 0,
  });
}

class BloodEntry {
  int id;

  String uid;

  DateTime date;
  double? glucose;
  double? ketones;
  String unit;

  BloodEntry({
    this.id = 0,
    required this.uid,
    required this.date,
    this.glucose,
    this.ketones,
    this.unit = 'mg/dL',
  });
}

class BodyEntry {
  int id;

  String uid;

  DateTime date;
  double? waistCm;
  double? hipsCm;
  double? chestCm;
  double? thighCm;

  BodyEntry({
    this.id = 0,
    required this.uid,
    required this.date,
    this.waistCm,
    this.hipsCm,
    this.chestCm,
    this.thighCm,
  });
}

class NoteEntry {
  int id;

  String uid;

  DateTime date;
  String text;
  int? fastId;

  NoteEntry({
    this.id = 0,
    required this.uid,
    required this.date,
    required this.text,
    this.fastId,
  });
}

class ConfigEntry {
  int id;

  String key;

  String value;

  ConfigEntry({this.id = 0, required this.key, required this.value});
}

class FeedbackEntry {
  int id;

  String uid;

  int rating;
  String text;
  DateTime createdAt;

  FeedbackEntry({
    this.id = 0,
    required this.uid,
    required this.rating,
    required this.text,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
