// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FastsTable extends Fasts with TableInfo<$FastsTable, FastRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FastsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<DateTime> end = GeneratedColumn<DateTime>(
    'end',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetHoursMeta = const VerificationMeta(
    'targetHours',
  );
  @override
  late final GeneratedColumn<int> targetHours = GeneratedColumn<int>(
    'target_hours',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(16),
  );
  static const VerificationMeta _targetMinutesMeta = const VerificationMeta(
    'targetMinutes',
  );
  @override
  late final GeneratedColumn<int> targetMinutes = GeneratedColumn<int>(
    'target_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planNameMeta = const VerificationMeta(
    'planName',
  );
  @override
  late final GeneratedColumn<String> planName = GeneratedColumn<String>(
    'plan_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    start,
    end,
    targetHours,
    targetMinutes,
    planName,
    note,
    rating,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fasts';
  @override
  VerificationContext validateIntegrity(
    Insertable<FastRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(
        _endMeta,
        end.isAcceptableOrUnknown(data['end']!, _endMeta),
      );
    }
    if (data.containsKey('target_hours')) {
      context.handle(
        _targetHoursMeta,
        targetHours.isAcceptableOrUnknown(
          data['target_hours']!,
          _targetHoursMeta,
        ),
      );
    }
    if (data.containsKey('target_minutes')) {
      context.handle(
        _targetMinutesMeta,
        targetMinutes.isAcceptableOrUnknown(
          data['target_minutes']!,
          _targetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('plan_name')) {
      context.handle(
        _planNameMeta,
        planName.isAcceptableOrUnknown(data['plan_name']!, _planNameMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FastRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FastRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start'],
      )!,
      end: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end'],
      ),
      targetHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_hours'],
      )!,
      targetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_minutes'],
      ),
      planName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_name'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $FastsTable createAlias(String alias) {
    return $FastsTable(attachedDatabase, alias);
  }
}

class FastRow extends DataClass implements Insertable<FastRow> {
  final int id;
  final String uid;
  final DateTime start;
  final DateTime? end;
  final int targetHours;
  final int? targetMinutes;
  final String? planName;
  final String? note;
  final int? rating;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const FastRow({
    required this.id,
    required this.uid,
    required this.start,
    this.end,
    required this.targetHours,
    this.targetMinutes,
    this.planName,
    this.note,
    this.rating,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['start'] = Variable<DateTime>(start);
    if (!nullToAbsent || end != null) {
      map['end'] = Variable<DateTime>(end);
    }
    map['target_hours'] = Variable<int>(targetHours);
    if (!nullToAbsent || targetMinutes != null) {
      map['target_minutes'] = Variable<int>(targetMinutes);
    }
    if (!nullToAbsent || planName != null) {
      map['plan_name'] = Variable<String>(planName);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<int>(rating);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  FastsCompanion toCompanion(bool nullToAbsent) {
    return FastsCompanion(
      id: Value(id),
      uid: Value(uid),
      start: Value(start),
      end: end == null && nullToAbsent ? const Value.absent() : Value(end),
      targetHours: Value(targetHours),
      targetMinutes: targetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(targetMinutes),
      planName: planName == null && nullToAbsent
          ? const Value.absent()
          : Value(planName),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory FastRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FastRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      start: serializer.fromJson<DateTime>(json['start']),
      end: serializer.fromJson<DateTime?>(json['end']),
      targetHours: serializer.fromJson<int>(json['targetHours']),
      targetMinutes: serializer.fromJson<int?>(json['targetMinutes']),
      planName: serializer.fromJson<String?>(json['planName']),
      note: serializer.fromJson<String?>(json['note']),
      rating: serializer.fromJson<int?>(json['rating']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'start': serializer.toJson<DateTime>(start),
      'end': serializer.toJson<DateTime?>(end),
      'targetHours': serializer.toJson<int>(targetHours),
      'targetMinutes': serializer.toJson<int?>(targetMinutes),
      'planName': serializer.toJson<String?>(planName),
      'note': serializer.toJson<String?>(note),
      'rating': serializer.toJson<int?>(rating),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  FastRow copyWith({
    int? id,
    String? uid,
    DateTime? start,
    Value<DateTime?> end = const Value.absent(),
    int? targetHours,
    Value<int?> targetMinutes = const Value.absent(),
    Value<String?> planName = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<int?> rating = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => FastRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    start: start ?? this.start,
    end: end.present ? end.value : this.end,
    targetHours: targetHours ?? this.targetHours,
    targetMinutes: targetMinutes.present
        ? targetMinutes.value
        : this.targetMinutes,
    planName: planName.present ? planName.value : this.planName,
    note: note.present ? note.value : this.note,
    rating: rating.present ? rating.value : this.rating,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  FastRow copyWithCompanion(FastsCompanion data) {
    return FastRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      targetHours: data.targetHours.present
          ? data.targetHours.value
          : this.targetHours,
      targetMinutes: data.targetMinutes.present
          ? data.targetMinutes.value
          : this.targetMinutes,
      planName: data.planName.present ? data.planName.value : this.planName,
      note: data.note.present ? data.note.value : this.note,
      rating: data.rating.present ? data.rating.value : this.rating,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FastRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('targetHours: $targetHours, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('planName: $planName, ')
          ..write('note: $note, ')
          ..write('rating: $rating, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uid,
    start,
    end,
    targetHours,
    targetMinutes,
    planName,
    note,
    rating,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FastRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.start == this.start &&
          other.end == this.end &&
          other.targetHours == this.targetHours &&
          other.targetMinutes == this.targetMinutes &&
          other.planName == this.planName &&
          other.note == this.note &&
          other.rating == this.rating &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class FastsCompanion extends UpdateCompanion<FastRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<DateTime> start;
  final Value<DateTime?> end;
  final Value<int> targetHours;
  final Value<int?> targetMinutes;
  final Value<String?> planName;
  final Value<String?> note;
  final Value<int?> rating;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  const FastsCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.targetHours = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.planName = const Value.absent(),
    this.note = const Value.absent(),
    this.rating = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  FastsCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required DateTime start,
    this.end = const Value.absent(),
    this.targetHours = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.planName = const Value.absent(),
    this.note = const Value.absent(),
    this.rating = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  }) : uid = Value(uid),
       start = Value(start);
  static Insertable<FastRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<DateTime>? start,
    Expression<DateTime>? end,
    Expression<int>? targetHours,
    Expression<int>? targetMinutes,
    Expression<String>? planName,
    Expression<String>? note,
    Expression<int>? rating,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (targetHours != null) 'target_hours': targetHours,
      if (targetMinutes != null) 'target_minutes': targetMinutes,
      if (planName != null) 'plan_name': planName,
      if (note != null) 'note': note,
      if (rating != null) 'rating': rating,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  FastsCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<DateTime>? start,
    Value<DateTime?>? end,
    Value<int>? targetHours,
    Value<int?>? targetMinutes,
    Value<String?>? planName,
    Value<String?>? note,
    Value<int?>? rating,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
  }) {
    return FastsCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      start: start ?? this.start,
      end: end ?? this.end,
      targetHours: targetHours ?? this.targetHours,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      planName: planName ?? this.planName,
      note: note ?? this.note,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<DateTime>(end.value);
    }
    if (targetHours.present) {
      map['target_hours'] = Variable<int>(targetHours.value);
    }
    if (targetMinutes.present) {
      map['target_minutes'] = Variable<int>(targetMinutes.value);
    }
    if (planName.present) {
      map['plan_name'] = Variable<String>(planName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FastsCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('targetHours: $targetHours, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('planName: $planName, ')
          ..write('note: $note, ')
          ..write('rating: $rating, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $PlansTable extends Plans with TableInfo<$PlansTable, PlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weeksMeta = const VerificationMeta('weeks');
  @override
  late final GeneratedColumn<int> weeks = GeneratedColumn<int>(
    'weeks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daysJsonMeta = const VerificationMeta(
    'daysJson',
  );
  @override
  late final GeneratedColumn<String> daysJson = GeneratedColumn<String>(
    'days_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _loopEnabledMeta = const VerificationMeta(
    'loopEnabled',
  );
  @override
  late final GeneratedColumn<bool> loopEnabled = GeneratedColumn<bool>(
    'loop_enabled',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("loop_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _eatHoursMeta = const VerificationMeta(
    'eatHours',
  );
  @override
  late final GeneratedColumn<int> eatHours = GeneratedColumn<int>(
    'eat_hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cyclePhaseMeta = const VerificationMeta(
    'cyclePhase',
  );
  @override
  late final GeneratedColumn<String> cyclePhase = GeneratedColumn<String>(
    'cycle_phase',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cyclePhaseStartedAtMeta =
      const VerificationMeta('cyclePhaseStartedAt');
  @override
  late final GeneratedColumn<DateTime> cyclePhaseStartedAt =
      GeneratedColumn<DateTime>(
        'cycle_phase_started_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _cycleNextAtMeta = const VerificationMeta(
    'cycleNextAt',
  );
  @override
  late final GeneratedColumn<DateTime> cycleNextAt = GeneratedColumn<DateTime>(
    'cycle_next_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    name,
    weeks,
    startDate,
    daysJson,
    isActive,
    loopEnabled,
    eatHours,
    cyclePhase,
    cyclePhaseStartedAt,
    cycleNextAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('weeks')) {
      context.handle(
        _weeksMeta,
        weeks.isAcceptableOrUnknown(data['weeks']!, _weeksMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('days_json')) {
      context.handle(
        _daysJsonMeta,
        daysJson.isAcceptableOrUnknown(data['days_json']!, _daysJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_daysJsonMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('loop_enabled')) {
      context.handle(
        _loopEnabledMeta,
        loopEnabled.isAcceptableOrUnknown(
          data['loop_enabled']!,
          _loopEnabledMeta,
        ),
      );
    }
    if (data.containsKey('eat_hours')) {
      context.handle(
        _eatHoursMeta,
        eatHours.isAcceptableOrUnknown(data['eat_hours']!, _eatHoursMeta),
      );
    }
    if (data.containsKey('cycle_phase')) {
      context.handle(
        _cyclePhaseMeta,
        cyclePhase.isAcceptableOrUnknown(data['cycle_phase']!, _cyclePhaseMeta),
      );
    }
    if (data.containsKey('cycle_phase_started_at')) {
      context.handle(
        _cyclePhaseStartedAtMeta,
        cyclePhaseStartedAt.isAcceptableOrUnknown(
          data['cycle_phase_started_at']!,
          _cyclePhaseStartedAtMeta,
        ),
      );
    }
    if (data.containsKey('cycle_next_at')) {
      context.handle(
        _cycleNextAtMeta,
        cycleNextAt.isAcceptableOrUnknown(
          data['cycle_next_at']!,
          _cycleNextAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      weeks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weeks'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      daysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}days_json'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      loopEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}loop_enabled'],
      ),
      eatHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eat_hours'],
      ),
      cyclePhase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_phase'],
      ),
      cyclePhaseStartedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cycle_phase_started_at'],
      ),
      cycleNextAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cycle_next_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlansTable createAlias(String alias) {
    return $PlansTable(attachedDatabase, alias);
  }
}

class PlanRow extends DataClass implements Insertable<PlanRow> {
  final int id;
  final String uid;
  final String name;
  final int weeks;
  final DateTime startDate;
  final String daysJson;
  final bool isActive;
  final bool? loopEnabled;
  final int? eatHours;
  final String? cyclePhase;
  final DateTime? cyclePhaseStartedAt;
  final DateTime? cycleNextAt;
  final DateTime createdAt;
  const PlanRow({
    required this.id,
    required this.uid,
    required this.name,
    required this.weeks,
    required this.startDate,
    required this.daysJson,
    required this.isActive,
    this.loopEnabled,
    this.eatHours,
    this.cyclePhase,
    this.cyclePhaseStartedAt,
    this.cycleNextAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['name'] = Variable<String>(name);
    map['weeks'] = Variable<int>(weeks);
    map['start_date'] = Variable<DateTime>(startDate);
    map['days_json'] = Variable<String>(daysJson);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || loopEnabled != null) {
      map['loop_enabled'] = Variable<bool>(loopEnabled);
    }
    if (!nullToAbsent || eatHours != null) {
      map['eat_hours'] = Variable<int>(eatHours);
    }
    if (!nullToAbsent || cyclePhase != null) {
      map['cycle_phase'] = Variable<String>(cyclePhase);
    }
    if (!nullToAbsent || cyclePhaseStartedAt != null) {
      map['cycle_phase_started_at'] = Variable<DateTime>(cyclePhaseStartedAt);
    }
    if (!nullToAbsent || cycleNextAt != null) {
      map['cycle_next_at'] = Variable<DateTime>(cycleNextAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlansCompanion toCompanion(bool nullToAbsent) {
    return PlansCompanion(
      id: Value(id),
      uid: Value(uid),
      name: Value(name),
      weeks: Value(weeks),
      startDate: Value(startDate),
      daysJson: Value(daysJson),
      isActive: Value(isActive),
      loopEnabled: loopEnabled == null && nullToAbsent
          ? const Value.absent()
          : Value(loopEnabled),
      eatHours: eatHours == null && nullToAbsent
          ? const Value.absent()
          : Value(eatHours),
      cyclePhase: cyclePhase == null && nullToAbsent
          ? const Value.absent()
          : Value(cyclePhase),
      cyclePhaseStartedAt: cyclePhaseStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cyclePhaseStartedAt),
      cycleNextAt: cycleNextAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleNextAt),
      createdAt: Value(createdAt),
    );
  }

  factory PlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      name: serializer.fromJson<String>(json['name']),
      weeks: serializer.fromJson<int>(json['weeks']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      daysJson: serializer.fromJson<String>(json['daysJson']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      loopEnabled: serializer.fromJson<bool?>(json['loopEnabled']),
      eatHours: serializer.fromJson<int?>(json['eatHours']),
      cyclePhase: serializer.fromJson<String?>(json['cyclePhase']),
      cyclePhaseStartedAt: serializer.fromJson<DateTime?>(
        json['cyclePhaseStartedAt'],
      ),
      cycleNextAt: serializer.fromJson<DateTime?>(json['cycleNextAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'name': serializer.toJson<String>(name),
      'weeks': serializer.toJson<int>(weeks),
      'startDate': serializer.toJson<DateTime>(startDate),
      'daysJson': serializer.toJson<String>(daysJson),
      'isActive': serializer.toJson<bool>(isActive),
      'loopEnabled': serializer.toJson<bool?>(loopEnabled),
      'eatHours': serializer.toJson<int?>(eatHours),
      'cyclePhase': serializer.toJson<String?>(cyclePhase),
      'cyclePhaseStartedAt': serializer.toJson<DateTime?>(cyclePhaseStartedAt),
      'cycleNextAt': serializer.toJson<DateTime?>(cycleNextAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PlanRow copyWith({
    int? id,
    String? uid,
    String? name,
    int? weeks,
    DateTime? startDate,
    String? daysJson,
    bool? isActive,
    Value<bool?> loopEnabled = const Value.absent(),
    Value<int?> eatHours = const Value.absent(),
    Value<String?> cyclePhase = const Value.absent(),
    Value<DateTime?> cyclePhaseStartedAt = const Value.absent(),
    Value<DateTime?> cycleNextAt = const Value.absent(),
    DateTime? createdAt,
  }) => PlanRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    name: name ?? this.name,
    weeks: weeks ?? this.weeks,
    startDate: startDate ?? this.startDate,
    daysJson: daysJson ?? this.daysJson,
    isActive: isActive ?? this.isActive,
    loopEnabled: loopEnabled.present ? loopEnabled.value : this.loopEnabled,
    eatHours: eatHours.present ? eatHours.value : this.eatHours,
    cyclePhase: cyclePhase.present ? cyclePhase.value : this.cyclePhase,
    cyclePhaseStartedAt: cyclePhaseStartedAt.present
        ? cyclePhaseStartedAt.value
        : this.cyclePhaseStartedAt,
    cycleNextAt: cycleNextAt.present ? cycleNextAt.value : this.cycleNextAt,
    createdAt: createdAt ?? this.createdAt,
  );
  PlanRow copyWithCompanion(PlansCompanion data) {
    return PlanRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      name: data.name.present ? data.name.value : this.name,
      weeks: data.weeks.present ? data.weeks.value : this.weeks,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      daysJson: data.daysJson.present ? data.daysJson.value : this.daysJson,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      loopEnabled: data.loopEnabled.present
          ? data.loopEnabled.value
          : this.loopEnabled,
      eatHours: data.eatHours.present ? data.eatHours.value : this.eatHours,
      cyclePhase: data.cyclePhase.present
          ? data.cyclePhase.value
          : this.cyclePhase,
      cyclePhaseStartedAt: data.cyclePhaseStartedAt.present
          ? data.cyclePhaseStartedAt.value
          : this.cyclePhaseStartedAt,
      cycleNextAt: data.cycleNextAt.present
          ? data.cycleNextAt.value
          : this.cycleNextAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('name: $name, ')
          ..write('weeks: $weeks, ')
          ..write('startDate: $startDate, ')
          ..write('daysJson: $daysJson, ')
          ..write('isActive: $isActive, ')
          ..write('loopEnabled: $loopEnabled, ')
          ..write('eatHours: $eatHours, ')
          ..write('cyclePhase: $cyclePhase, ')
          ..write('cyclePhaseStartedAt: $cyclePhaseStartedAt, ')
          ..write('cycleNextAt: $cycleNextAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uid,
    name,
    weeks,
    startDate,
    daysJson,
    isActive,
    loopEnabled,
    eatHours,
    cyclePhase,
    cyclePhaseStartedAt,
    cycleNextAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.name == this.name &&
          other.weeks == this.weeks &&
          other.startDate == this.startDate &&
          other.daysJson == this.daysJson &&
          other.isActive == this.isActive &&
          other.loopEnabled == this.loopEnabled &&
          other.eatHours == this.eatHours &&
          other.cyclePhase == this.cyclePhase &&
          other.cyclePhaseStartedAt == this.cyclePhaseStartedAt &&
          other.cycleNextAt == this.cycleNextAt &&
          other.createdAt == this.createdAt);
}

class PlansCompanion extends UpdateCompanion<PlanRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<String> name;
  final Value<int> weeks;
  final Value<DateTime> startDate;
  final Value<String> daysJson;
  final Value<bool> isActive;
  final Value<bool?> loopEnabled;
  final Value<int?> eatHours;
  final Value<String?> cyclePhase;
  final Value<DateTime?> cyclePhaseStartedAt;
  final Value<DateTime?> cycleNextAt;
  final Value<DateTime> createdAt;
  const PlansCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.name = const Value.absent(),
    this.weeks = const Value.absent(),
    this.startDate = const Value.absent(),
    this.daysJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.loopEnabled = const Value.absent(),
    this.eatHours = const Value.absent(),
    this.cyclePhase = const Value.absent(),
    this.cyclePhaseStartedAt = const Value.absent(),
    this.cycleNextAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PlansCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required String name,
    this.weeks = const Value.absent(),
    required DateTime startDate,
    required String daysJson,
    this.isActive = const Value.absent(),
    this.loopEnabled = const Value.absent(),
    this.eatHours = const Value.absent(),
    this.cyclePhase = const Value.absent(),
    this.cyclePhaseStartedAt = const Value.absent(),
    this.cycleNextAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : uid = Value(uid),
       name = Value(name),
       startDate = Value(startDate),
       daysJson = Value(daysJson);
  static Insertable<PlanRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<String>? name,
    Expression<int>? weeks,
    Expression<DateTime>? startDate,
    Expression<String>? daysJson,
    Expression<bool>? isActive,
    Expression<bool>? loopEnabled,
    Expression<int>? eatHours,
    Expression<String>? cyclePhase,
    Expression<DateTime>? cyclePhaseStartedAt,
    Expression<DateTime>? cycleNextAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (name != null) 'name': name,
      if (weeks != null) 'weeks': weeks,
      if (startDate != null) 'start_date': startDate,
      if (daysJson != null) 'days_json': daysJson,
      if (isActive != null) 'is_active': isActive,
      if (loopEnabled != null) 'loop_enabled': loopEnabled,
      if (eatHours != null) 'eat_hours': eatHours,
      if (cyclePhase != null) 'cycle_phase': cyclePhase,
      if (cyclePhaseStartedAt != null)
        'cycle_phase_started_at': cyclePhaseStartedAt,
      if (cycleNextAt != null) 'cycle_next_at': cycleNextAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PlansCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<String>? name,
    Value<int>? weeks,
    Value<DateTime>? startDate,
    Value<String>? daysJson,
    Value<bool>? isActive,
    Value<bool?>? loopEnabled,
    Value<int?>? eatHours,
    Value<String?>? cyclePhase,
    Value<DateTime?>? cyclePhaseStartedAt,
    Value<DateTime?>? cycleNextAt,
    Value<DateTime>? createdAt,
  }) {
    return PlansCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      weeks: weeks ?? this.weeks,
      startDate: startDate ?? this.startDate,
      daysJson: daysJson ?? this.daysJson,
      isActive: isActive ?? this.isActive,
      loopEnabled: loopEnabled ?? this.loopEnabled,
      eatHours: eatHours ?? this.eatHours,
      cyclePhase: cyclePhase ?? this.cyclePhase,
      cyclePhaseStartedAt: cyclePhaseStartedAt ?? this.cyclePhaseStartedAt,
      cycleNextAt: cycleNextAt ?? this.cycleNextAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (weeks.present) {
      map['weeks'] = Variable<int>(weeks.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (daysJson.present) {
      map['days_json'] = Variable<String>(daysJson.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (loopEnabled.present) {
      map['loop_enabled'] = Variable<bool>(loopEnabled.value);
    }
    if (eatHours.present) {
      map['eat_hours'] = Variable<int>(eatHours.value);
    }
    if (cyclePhase.present) {
      map['cycle_phase'] = Variable<String>(cyclePhase.value);
    }
    if (cyclePhaseStartedAt.present) {
      map['cycle_phase_started_at'] = Variable<DateTime>(
        cyclePhaseStartedAt.value,
      );
    }
    if (cycleNextAt.present) {
      map['cycle_next_at'] = Variable<DateTime>(cycleNextAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlansCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('name: $name, ')
          ..write('weeks: $weeks, ')
          ..write('startDate: $startDate, ')
          ..write('daysJson: $daysJson, ')
          ..write('isActive: $isActive, ')
          ..write('loopEnabled: $loopEnabled, ')
          ..write('eatHours: $eatHours, ')
          ..write('cyclePhase: $cyclePhase, ')
          ..write('cyclePhaseStartedAt: $cyclePhaseStartedAt, ')
          ..write('cycleNextAt: $cycleNextAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PlanTemplatesTable extends PlanTemplates
    with TableInfo<$PlanTemplatesTable, PlanTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weeksMeta = const VerificationMeta('weeks');
  @override
  late final GeneratedColumn<int> weeks = GeneratedColumn<int>(
    'weeks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _daysJsonMeta = const VerificationMeta(
    'daysJson',
  );
  @override
  late final GeneratedColumn<String> daysJson = GeneratedColumn<String>(
    'days_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fastingHoursMeta = const VerificationMeta(
    'fastingHours',
  );
  @override
  late final GeneratedColumn<int> fastingHours = GeneratedColumn<int>(
    'fasting_hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eatHoursMeta = const VerificationMeta(
    'eatHours',
  );
  @override
  late final GeneratedColumn<int> eatHours = GeneratedColumn<int>(
    'eat_hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLoopEnabledMeta = const VerificationMeta(
    'isLoopEnabled',
  );
  @override
  late final GeneratedColumn<bool> isLoopEnabled = GeneratedColumn<bool>(
    'is_loop_enabled',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_loop_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    name,
    weeks,
    daysJson,
    fastingHours,
    eatHours,
    description,
    isLoopEnabled,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanTemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('weeks')) {
      context.handle(
        _weeksMeta,
        weeks.isAcceptableOrUnknown(data['weeks']!, _weeksMeta),
      );
    }
    if (data.containsKey('days_json')) {
      context.handle(
        _daysJsonMeta,
        daysJson.isAcceptableOrUnknown(data['days_json']!, _daysJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_daysJsonMeta);
    }
    if (data.containsKey('fasting_hours')) {
      context.handle(
        _fastingHoursMeta,
        fastingHours.isAcceptableOrUnknown(
          data['fasting_hours']!,
          _fastingHoursMeta,
        ),
      );
    }
    if (data.containsKey('eat_hours')) {
      context.handle(
        _eatHoursMeta,
        eatHours.isAcceptableOrUnknown(data['eat_hours']!, _eatHoursMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_loop_enabled')) {
      context.handle(
        _isLoopEnabledMeta,
        isLoopEnabled.isAcceptableOrUnknown(
          data['is_loop_enabled']!,
          _isLoopEnabledMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanTemplateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      weeks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weeks'],
      )!,
      daysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}days_json'],
      )!,
      fastingHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fasting_hours'],
      ),
      eatHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eat_hours'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isLoopEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_loop_enabled'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlanTemplatesTable createAlias(String alias) {
    return $PlanTemplatesTable(attachedDatabase, alias);
  }
}

class PlanTemplateRow extends DataClass implements Insertable<PlanTemplateRow> {
  final int id;
  final String uid;
  final String name;
  final int weeks;
  final String daysJson;
  final int? fastingHours;
  final int? eatHours;
  final String? description;
  final bool? isLoopEnabled;
  final DateTime createdAt;
  const PlanTemplateRow({
    required this.id,
    required this.uid,
    required this.name,
    required this.weeks,
    required this.daysJson,
    this.fastingHours,
    this.eatHours,
    this.description,
    this.isLoopEnabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['name'] = Variable<String>(name);
    map['weeks'] = Variable<int>(weeks);
    map['days_json'] = Variable<String>(daysJson);
    if (!nullToAbsent || fastingHours != null) {
      map['fasting_hours'] = Variable<int>(fastingHours);
    }
    if (!nullToAbsent || eatHours != null) {
      map['eat_hours'] = Variable<int>(eatHours);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || isLoopEnabled != null) {
      map['is_loop_enabled'] = Variable<bool>(isLoopEnabled);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlanTemplatesCompanion toCompanion(bool nullToAbsent) {
    return PlanTemplatesCompanion(
      id: Value(id),
      uid: Value(uid),
      name: Value(name),
      weeks: Value(weeks),
      daysJson: Value(daysJson),
      fastingHours: fastingHours == null && nullToAbsent
          ? const Value.absent()
          : Value(fastingHours),
      eatHours: eatHours == null && nullToAbsent
          ? const Value.absent()
          : Value(eatHours),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isLoopEnabled: isLoopEnabled == null && nullToAbsent
          ? const Value.absent()
          : Value(isLoopEnabled),
      createdAt: Value(createdAt),
    );
  }

  factory PlanTemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanTemplateRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      name: serializer.fromJson<String>(json['name']),
      weeks: serializer.fromJson<int>(json['weeks']),
      daysJson: serializer.fromJson<String>(json['daysJson']),
      fastingHours: serializer.fromJson<int?>(json['fastingHours']),
      eatHours: serializer.fromJson<int?>(json['eatHours']),
      description: serializer.fromJson<String?>(json['description']),
      isLoopEnabled: serializer.fromJson<bool?>(json['isLoopEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'name': serializer.toJson<String>(name),
      'weeks': serializer.toJson<int>(weeks),
      'daysJson': serializer.toJson<String>(daysJson),
      'fastingHours': serializer.toJson<int?>(fastingHours),
      'eatHours': serializer.toJson<int?>(eatHours),
      'description': serializer.toJson<String?>(description),
      'isLoopEnabled': serializer.toJson<bool?>(isLoopEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PlanTemplateRow copyWith({
    int? id,
    String? uid,
    String? name,
    int? weeks,
    String? daysJson,
    Value<int?> fastingHours = const Value.absent(),
    Value<int?> eatHours = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<bool?> isLoopEnabled = const Value.absent(),
    DateTime? createdAt,
  }) => PlanTemplateRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    name: name ?? this.name,
    weeks: weeks ?? this.weeks,
    daysJson: daysJson ?? this.daysJson,
    fastingHours: fastingHours.present ? fastingHours.value : this.fastingHours,
    eatHours: eatHours.present ? eatHours.value : this.eatHours,
    description: description.present ? description.value : this.description,
    isLoopEnabled: isLoopEnabled.present
        ? isLoopEnabled.value
        : this.isLoopEnabled,
    createdAt: createdAt ?? this.createdAt,
  );
  PlanTemplateRow copyWithCompanion(PlanTemplatesCompanion data) {
    return PlanTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      name: data.name.present ? data.name.value : this.name,
      weeks: data.weeks.present ? data.weeks.value : this.weeks,
      daysJson: data.daysJson.present ? data.daysJson.value : this.daysJson,
      fastingHours: data.fastingHours.present
          ? data.fastingHours.value
          : this.fastingHours,
      eatHours: data.eatHours.present ? data.eatHours.value : this.eatHours,
      description: data.description.present
          ? data.description.value
          : this.description,
      isLoopEnabled: data.isLoopEnabled.present
          ? data.isLoopEnabled.value
          : this.isLoopEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanTemplateRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('name: $name, ')
          ..write('weeks: $weeks, ')
          ..write('daysJson: $daysJson, ')
          ..write('fastingHours: $fastingHours, ')
          ..write('eatHours: $eatHours, ')
          ..write('description: $description, ')
          ..write('isLoopEnabled: $isLoopEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uid,
    name,
    weeks,
    daysJson,
    fastingHours,
    eatHours,
    description,
    isLoopEnabled,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanTemplateRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.name == this.name &&
          other.weeks == this.weeks &&
          other.daysJson == this.daysJson &&
          other.fastingHours == this.fastingHours &&
          other.eatHours == this.eatHours &&
          other.description == this.description &&
          other.isLoopEnabled == this.isLoopEnabled &&
          other.createdAt == this.createdAt);
}

class PlanTemplatesCompanion extends UpdateCompanion<PlanTemplateRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<String> name;
  final Value<int> weeks;
  final Value<String> daysJson;
  final Value<int?> fastingHours;
  final Value<int?> eatHours;
  final Value<String?> description;
  final Value<bool?> isLoopEnabled;
  final Value<DateTime> createdAt;
  const PlanTemplatesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.name = const Value.absent(),
    this.weeks = const Value.absent(),
    this.daysJson = const Value.absent(),
    this.fastingHours = const Value.absent(),
    this.eatHours = const Value.absent(),
    this.description = const Value.absent(),
    this.isLoopEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PlanTemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required String name,
    this.weeks = const Value.absent(),
    required String daysJson,
    this.fastingHours = const Value.absent(),
    this.eatHours = const Value.absent(),
    this.description = const Value.absent(),
    this.isLoopEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : uid = Value(uid),
       name = Value(name),
       daysJson = Value(daysJson);
  static Insertable<PlanTemplateRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<String>? name,
    Expression<int>? weeks,
    Expression<String>? daysJson,
    Expression<int>? fastingHours,
    Expression<int>? eatHours,
    Expression<String>? description,
    Expression<bool>? isLoopEnabled,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (name != null) 'name': name,
      if (weeks != null) 'weeks': weeks,
      if (daysJson != null) 'days_json': daysJson,
      if (fastingHours != null) 'fasting_hours': fastingHours,
      if (eatHours != null) 'eat_hours': eatHours,
      if (description != null) 'description': description,
      if (isLoopEnabled != null) 'is_loop_enabled': isLoopEnabled,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PlanTemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<String>? name,
    Value<int>? weeks,
    Value<String>? daysJson,
    Value<int?>? fastingHours,
    Value<int?>? eatHours,
    Value<String?>? description,
    Value<bool?>? isLoopEnabled,
    Value<DateTime>? createdAt,
  }) {
    return PlanTemplatesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      weeks: weeks ?? this.weeks,
      daysJson: daysJson ?? this.daysJson,
      fastingHours: fastingHours ?? this.fastingHours,
      eatHours: eatHours ?? this.eatHours,
      description: description ?? this.description,
      isLoopEnabled: isLoopEnabled ?? this.isLoopEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (weeks.present) {
      map['weeks'] = Variable<int>(weeks.value);
    }
    if (daysJson.present) {
      map['days_json'] = Variable<String>(daysJson.value);
    }
    if (fastingHours.present) {
      map['fasting_hours'] = Variable<int>(fastingHours.value);
    }
    if (eatHours.present) {
      map['eat_hours'] = Variable<int>(eatHours.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isLoopEnabled.present) {
      map['is_loop_enabled'] = Variable<bool>(isLoopEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('name: $name, ')
          ..write('weeks: $weeks, ')
          ..write('daysJson: $daysJson, ')
          ..write('fastingHours: $fastingHours, ')
          ..write('eatHours: $eatHours, ')
          ..write('description: $description, ')
          ..write('isLoopEnabled: $isLoopEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WeightEntriesTable extends WeightEntries
    with TableInfo<$WeightEntriesTable, WeightRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    date,
    value,
    unit,
    source,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $WeightEntriesTable createAlias(String alias) {
    return $WeightEntriesTable(attachedDatabase, alias);
  }
}

class WeightRow extends DataClass implements Insertable<WeightRow> {
  final int id;
  final String uid;
  final DateTime date;
  final double value;
  final String unit;
  final String source;
  final String? note;
  const WeightRow({
    required this.id,
    required this.uid,
    required this.date,
    required this.value,
    required this.unit,
    required this.source,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['date'] = Variable<DateTime>(date);
    map['value'] = Variable<double>(value);
    map['unit'] = Variable<String>(unit);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  WeightEntriesCompanion toCompanion(bool nullToAbsent) {
    return WeightEntriesCompanion(
      id: Value(id),
      uid: Value(uid),
      date: Value(date),
      value: Value(value),
      unit: Value(unit),
      source: Value(source),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory WeightRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      date: serializer.fromJson<DateTime>(json['date']),
      value: serializer.fromJson<double>(json['value']),
      unit: serializer.fromJson<String>(json['unit']),
      source: serializer.fromJson<String>(json['source']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'date': serializer.toJson<DateTime>(date),
      'value': serializer.toJson<double>(value),
      'unit': serializer.toJson<String>(unit),
      'source': serializer.toJson<String>(source),
      'note': serializer.toJson<String?>(note),
    };
  }

  WeightRow copyWith({
    int? id,
    String? uid,
    DateTime? date,
    double? value,
    String? unit,
    String? source,
    Value<String?> note = const Value.absent(),
  }) => WeightRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    date: date ?? this.date,
    value: value ?? this.value,
    unit: unit ?? this.unit,
    source: source ?? this.source,
    note: note.present ? note.value : this.note,
  );
  WeightRow copyWithCompanion(WeightEntriesCompanion data) {
    return WeightRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      date: data.date.present ? data.date.value : this.date,
      value: data.value.present ? data.value.value : this.value,
      unit: data.unit.present ? data.unit.value : this.unit,
      source: data.source.present ? data.source.value : this.source,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('source: $source, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uid, date, value, unit, source, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.date == this.date &&
          other.value == this.value &&
          other.unit == this.unit &&
          other.source == this.source &&
          other.note == this.note);
}

class WeightEntriesCompanion extends UpdateCompanion<WeightRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<DateTime> date;
  final Value<double> value;
  final Value<String> unit;
  final Value<String> source;
  final Value<String?> note;
  const WeightEntriesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.date = const Value.absent(),
    this.value = const Value.absent(),
    this.unit = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
  });
  WeightEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required DateTime date,
    required double value,
    this.unit = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
  }) : uid = Value(uid),
       date = Value(date),
       value = Value(value);
  static Insertable<WeightRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<DateTime>? date,
    Expression<double>? value,
    Expression<String>? unit,
    Expression<String>? source,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (date != null) 'date': date,
      if (value != null) 'value': value,
      if (unit != null) 'unit': unit,
      if (source != null) 'source': source,
      if (note != null) 'note': note,
    });
  }

  WeightEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<DateTime>? date,
    Value<double>? value,
    Value<String>? unit,
    Value<String>? source,
    Value<String?>? note,
  }) {
    return WeightEntriesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      date: date ?? this.date,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      source: source ?? this.source,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('source: $source, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $WaterEntriesTable extends WaterEntries
    with TableInfo<$WaterEntriesTable, WaterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMlMeta = const VerificationMeta(
    'amountMl',
  );
  @override
  late final GeneratedColumn<int> amountMl = GeneratedColumn<int>(
    'amount_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, uid, date, amountMl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount_ml')) {
      context.handle(
        _amountMlMeta,
        amountMl.isAcceptableOrUnknown(data['amount_ml']!, _amountMlMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMlMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      amountMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_ml'],
      )!,
    );
  }

  @override
  $WaterEntriesTable createAlias(String alias) {
    return $WaterEntriesTable(attachedDatabase, alias);
  }
}

class WaterRow extends DataClass implements Insertable<WaterRow> {
  final int id;
  final String uid;
  final DateTime date;
  final int amountMl;
  const WaterRow({
    required this.id,
    required this.uid,
    required this.date,
    required this.amountMl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['date'] = Variable<DateTime>(date);
    map['amount_ml'] = Variable<int>(amountMl);
    return map;
  }

  WaterEntriesCompanion toCompanion(bool nullToAbsent) {
    return WaterEntriesCompanion(
      id: Value(id),
      uid: Value(uid),
      date: Value(date),
      amountMl: Value(amountMl),
    );
  }

  factory WaterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      date: serializer.fromJson<DateTime>(json['date']),
      amountMl: serializer.fromJson<int>(json['amountMl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'date': serializer.toJson<DateTime>(date),
      'amountMl': serializer.toJson<int>(amountMl),
    };
  }

  WaterRow copyWith({int? id, String? uid, DateTime? date, int? amountMl}) =>
      WaterRow(
        id: id ?? this.id,
        uid: uid ?? this.uid,
        date: date ?? this.date,
        amountMl: amountMl ?? this.amountMl,
      );
  WaterRow copyWithCompanion(WaterEntriesCompanion data) {
    return WaterRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      date: data.date.present ? data.date.value : this.date,
      amountMl: data.amountMl.present ? data.amountMl.value : this.amountMl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('amountMl: $amountMl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uid, date, amountMl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.date == this.date &&
          other.amountMl == this.amountMl);
}

class WaterEntriesCompanion extends UpdateCompanion<WaterRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<DateTime> date;
  final Value<int> amountMl;
  const WaterEntriesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.date = const Value.absent(),
    this.amountMl = const Value.absent(),
  });
  WaterEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required DateTime date,
    required int amountMl,
  }) : uid = Value(uid),
       date = Value(date),
       amountMl = Value(amountMl);
  static Insertable<WaterRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<DateTime>? date,
    Expression<int>? amountMl,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (date != null) 'date': date,
      if (amountMl != null) 'amount_ml': amountMl,
    });
  }

  WaterEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<DateTime>? date,
    Value<int>? amountMl,
  }) {
    return WaterEntriesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      date: date ?? this.date,
      amountMl: amountMl ?? this.amountMl,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (amountMl.present) {
      map['amount_ml'] = Variable<int>(amountMl.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('amountMl: $amountMl')
          ..write(')'))
        .toString();
  }
}

class $ElectrolyteEntriesTable extends ElectrolyteEntries
    with TableInfo<$ElectrolyteEntriesTable, ElectrolyteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ElectrolyteEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sodiumMgMeta = const VerificationMeta(
    'sodiumMg',
  );
  @override
  late final GeneratedColumn<int> sodiumMg = GeneratedColumn<int>(
    'sodium_mg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _potassiumMgMeta = const VerificationMeta(
    'potassiumMg',
  );
  @override
  late final GeneratedColumn<int> potassiumMg = GeneratedColumn<int>(
    'potassium_mg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _magnesiumMgMeta = const VerificationMeta(
    'magnesiumMg',
  );
  @override
  late final GeneratedColumn<int> magnesiumMg = GeneratedColumn<int>(
    'magnesium_mg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    date,
    sodiumMg,
    potassiumMg,
    magnesiumMg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'electrolyte_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ElectrolyteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('sodium_mg')) {
      context.handle(
        _sodiumMgMeta,
        sodiumMg.isAcceptableOrUnknown(data['sodium_mg']!, _sodiumMgMeta),
      );
    }
    if (data.containsKey('potassium_mg')) {
      context.handle(
        _potassiumMgMeta,
        potassiumMg.isAcceptableOrUnknown(
          data['potassium_mg']!,
          _potassiumMgMeta,
        ),
      );
    }
    if (data.containsKey('magnesium_mg')) {
      context.handle(
        _magnesiumMgMeta,
        magnesiumMg.isAcceptableOrUnknown(
          data['magnesium_mg']!,
          _magnesiumMgMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ElectrolyteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ElectrolyteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      sodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sodium_mg'],
      )!,
      potassiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}potassium_mg'],
      )!,
      magnesiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}magnesium_mg'],
      )!,
    );
  }

  @override
  $ElectrolyteEntriesTable createAlias(String alias) {
    return $ElectrolyteEntriesTable(attachedDatabase, alias);
  }
}

class ElectrolyteRow extends DataClass implements Insertable<ElectrolyteRow> {
  final int id;
  final String uid;
  final DateTime date;
  final int sodiumMg;
  final int potassiumMg;
  final int magnesiumMg;
  const ElectrolyteRow({
    required this.id,
    required this.uid,
    required this.date,
    required this.sodiumMg,
    required this.potassiumMg,
    required this.magnesiumMg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['date'] = Variable<DateTime>(date);
    map['sodium_mg'] = Variable<int>(sodiumMg);
    map['potassium_mg'] = Variable<int>(potassiumMg);
    map['magnesium_mg'] = Variable<int>(magnesiumMg);
    return map;
  }

  ElectrolyteEntriesCompanion toCompanion(bool nullToAbsent) {
    return ElectrolyteEntriesCompanion(
      id: Value(id),
      uid: Value(uid),
      date: Value(date),
      sodiumMg: Value(sodiumMg),
      potassiumMg: Value(potassiumMg),
      magnesiumMg: Value(magnesiumMg),
    );
  }

  factory ElectrolyteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ElectrolyteRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      date: serializer.fromJson<DateTime>(json['date']),
      sodiumMg: serializer.fromJson<int>(json['sodiumMg']),
      potassiumMg: serializer.fromJson<int>(json['potassiumMg']),
      magnesiumMg: serializer.fromJson<int>(json['magnesiumMg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'date': serializer.toJson<DateTime>(date),
      'sodiumMg': serializer.toJson<int>(sodiumMg),
      'potassiumMg': serializer.toJson<int>(potassiumMg),
      'magnesiumMg': serializer.toJson<int>(magnesiumMg),
    };
  }

  ElectrolyteRow copyWith({
    int? id,
    String? uid,
    DateTime? date,
    int? sodiumMg,
    int? potassiumMg,
    int? magnesiumMg,
  }) => ElectrolyteRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    date: date ?? this.date,
    sodiumMg: sodiumMg ?? this.sodiumMg,
    potassiumMg: potassiumMg ?? this.potassiumMg,
    magnesiumMg: magnesiumMg ?? this.magnesiumMg,
  );
  ElectrolyteRow copyWithCompanion(ElectrolyteEntriesCompanion data) {
    return ElectrolyteRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      date: data.date.present ? data.date.value : this.date,
      sodiumMg: data.sodiumMg.present ? data.sodiumMg.value : this.sodiumMg,
      potassiumMg: data.potassiumMg.present
          ? data.potassiumMg.value
          : this.potassiumMg,
      magnesiumMg: data.magnesiumMg.present
          ? data.magnesiumMg.value
          : this.magnesiumMg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ElectrolyteRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('magnesiumMg: $magnesiumMg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uid, date, sodiumMg, potassiumMg, magnesiumMg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ElectrolyteRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.date == this.date &&
          other.sodiumMg == this.sodiumMg &&
          other.potassiumMg == this.potassiumMg &&
          other.magnesiumMg == this.magnesiumMg);
}

class ElectrolyteEntriesCompanion extends UpdateCompanion<ElectrolyteRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<DateTime> date;
  final Value<int> sodiumMg;
  final Value<int> potassiumMg;
  final Value<int> magnesiumMg;
  const ElectrolyteEntriesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.date = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
  });
  ElectrolyteEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required DateTime date,
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
  }) : uid = Value(uid),
       date = Value(date);
  static Insertable<ElectrolyteRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<DateTime>? date,
    Expression<int>? sodiumMg,
    Expression<int>? potassiumMg,
    Expression<int>? magnesiumMg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (date != null) 'date': date,
      if (sodiumMg != null) 'sodium_mg': sodiumMg,
      if (potassiumMg != null) 'potassium_mg': potassiumMg,
      if (magnesiumMg != null) 'magnesium_mg': magnesiumMg,
    });
  }

  ElectrolyteEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<DateTime>? date,
    Value<int>? sodiumMg,
    Value<int>? potassiumMg,
    Value<int>? magnesiumMg,
  }) {
    return ElectrolyteEntriesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      date: date ?? this.date,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      potassiumMg: potassiumMg ?? this.potassiumMg,
      magnesiumMg: magnesiumMg ?? this.magnesiumMg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (sodiumMg.present) {
      map['sodium_mg'] = Variable<int>(sodiumMg.value);
    }
    if (potassiumMg.present) {
      map['potassium_mg'] = Variable<int>(potassiumMg.value);
    }
    if (magnesiumMg.present) {
      map['magnesium_mg'] = Variable<int>(magnesiumMg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ElectrolyteEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('magnesiumMg: $magnesiumMg')
          ..write(')'))
        .toString();
  }
}

class $BloodEntriesTable extends BloodEntries
    with TableInfo<$BloodEntriesTable, BloodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BloodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _glucoseMeta = const VerificationMeta(
    'glucose',
  );
  @override
  late final GeneratedColumn<double> glucose = GeneratedColumn<double>(
    'glucose',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ketonesMeta = const VerificationMeta(
    'ketones',
  );
  @override
  late final GeneratedColumn<double> ketones = GeneratedColumn<double>(
    'ketones',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mg/dL'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, uid, date, glucose, ketones, unit];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'blood_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<BloodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('glucose')) {
      context.handle(
        _glucoseMeta,
        glucose.isAcceptableOrUnknown(data['glucose']!, _glucoseMeta),
      );
    }
    if (data.containsKey('ketones')) {
      context.handle(
        _ketonesMeta,
        ketones.isAcceptableOrUnknown(data['ketones']!, _ketonesMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BloodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BloodRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      glucose: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}glucose'],
      ),
      ketones: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ketones'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
    );
  }

  @override
  $BloodEntriesTable createAlias(String alias) {
    return $BloodEntriesTable(attachedDatabase, alias);
  }
}

class BloodRow extends DataClass implements Insertable<BloodRow> {
  final int id;
  final String uid;
  final DateTime date;
  final double? glucose;
  final double? ketones;
  final String unit;
  const BloodRow({
    required this.id,
    required this.uid,
    required this.date,
    this.glucose,
    this.ketones,
    required this.unit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || glucose != null) {
      map['glucose'] = Variable<double>(glucose);
    }
    if (!nullToAbsent || ketones != null) {
      map['ketones'] = Variable<double>(ketones);
    }
    map['unit'] = Variable<String>(unit);
    return map;
  }

  BloodEntriesCompanion toCompanion(bool nullToAbsent) {
    return BloodEntriesCompanion(
      id: Value(id),
      uid: Value(uid),
      date: Value(date),
      glucose: glucose == null && nullToAbsent
          ? const Value.absent()
          : Value(glucose),
      ketones: ketones == null && nullToAbsent
          ? const Value.absent()
          : Value(ketones),
      unit: Value(unit),
    );
  }

  factory BloodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BloodRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      date: serializer.fromJson<DateTime>(json['date']),
      glucose: serializer.fromJson<double?>(json['glucose']),
      ketones: serializer.fromJson<double?>(json['ketones']),
      unit: serializer.fromJson<String>(json['unit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'date': serializer.toJson<DateTime>(date),
      'glucose': serializer.toJson<double?>(glucose),
      'ketones': serializer.toJson<double?>(ketones),
      'unit': serializer.toJson<String>(unit),
    };
  }

  BloodRow copyWith({
    int? id,
    String? uid,
    DateTime? date,
    Value<double?> glucose = const Value.absent(),
    Value<double?> ketones = const Value.absent(),
    String? unit,
  }) => BloodRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    date: date ?? this.date,
    glucose: glucose.present ? glucose.value : this.glucose,
    ketones: ketones.present ? ketones.value : this.ketones,
    unit: unit ?? this.unit,
  );
  BloodRow copyWithCompanion(BloodEntriesCompanion data) {
    return BloodRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      date: data.date.present ? data.date.value : this.date,
      glucose: data.glucose.present ? data.glucose.value : this.glucose,
      ketones: data.ketones.present ? data.ketones.value : this.ketones,
      unit: data.unit.present ? data.unit.value : this.unit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BloodRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('glucose: $glucose, ')
          ..write('ketones: $ketones, ')
          ..write('unit: $unit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uid, date, glucose, ketones, unit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BloodRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.date == this.date &&
          other.glucose == this.glucose &&
          other.ketones == this.ketones &&
          other.unit == this.unit);
}

class BloodEntriesCompanion extends UpdateCompanion<BloodRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<DateTime> date;
  final Value<double?> glucose;
  final Value<double?> ketones;
  final Value<String> unit;
  const BloodEntriesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.date = const Value.absent(),
    this.glucose = const Value.absent(),
    this.ketones = const Value.absent(),
    this.unit = const Value.absent(),
  });
  BloodEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required DateTime date,
    this.glucose = const Value.absent(),
    this.ketones = const Value.absent(),
    this.unit = const Value.absent(),
  }) : uid = Value(uid),
       date = Value(date);
  static Insertable<BloodRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<DateTime>? date,
    Expression<double>? glucose,
    Expression<double>? ketones,
    Expression<String>? unit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (date != null) 'date': date,
      if (glucose != null) 'glucose': glucose,
      if (ketones != null) 'ketones': ketones,
      if (unit != null) 'unit': unit,
    });
  }

  BloodEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<DateTime>? date,
    Value<double?>? glucose,
    Value<double?>? ketones,
    Value<String>? unit,
  }) {
    return BloodEntriesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      date: date ?? this.date,
      glucose: glucose ?? this.glucose,
      ketones: ketones ?? this.ketones,
      unit: unit ?? this.unit,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (glucose.present) {
      map['glucose'] = Variable<double>(glucose.value);
    }
    if (ketones.present) {
      map['ketones'] = Variable<double>(ketones.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BloodEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('glucose: $glucose, ')
          ..write('ketones: $ketones, ')
          ..write('unit: $unit')
          ..write(')'))
        .toString();
  }
}

class $BodyEntriesTable extends BodyEntries
    with TableInfo<$BodyEntriesTable, BodyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipsCmMeta = const VerificationMeta('hipsCm');
  @override
  late final GeneratedColumn<double> hipsCm = GeneratedColumn<double>(
    'hips_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestCmMeta = const VerificationMeta(
    'chestCm',
  );
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
    'chest_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thighCmMeta = const VerificationMeta(
    'thighCm',
  );
  @override
  late final GeneratedColumn<double> thighCm = GeneratedColumn<double>(
    'thigh_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    date,
    waistCm,
    hipsCm,
    chestCm,
    thighCm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('hips_cm')) {
      context.handle(
        _hipsCmMeta,
        hipsCm.isAcceptableOrUnknown(data['hips_cm']!, _hipsCmMeta),
      );
    }
    if (data.containsKey('chest_cm')) {
      context.handle(
        _chestCmMeta,
        chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta),
      );
    }
    if (data.containsKey('thigh_cm')) {
      context.handle(
        _thighCmMeta,
        thighCm.isAcceptableOrUnknown(data['thigh_cm']!, _thighCmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      hipsCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hips_cm'],
      ),
      chestCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chest_cm'],
      ),
      thighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thigh_cm'],
      ),
    );
  }

  @override
  $BodyEntriesTable createAlias(String alias) {
    return $BodyEntriesTable(attachedDatabase, alias);
  }
}

class BodyRow extends DataClass implements Insertable<BodyRow> {
  final int id;
  final String uid;
  final DateTime date;
  final double? waistCm;
  final double? hipsCm;
  final double? chestCm;
  final double? thighCm;
  const BodyRow({
    required this.id,
    required this.uid,
    required this.date,
    this.waistCm,
    this.hipsCm,
    this.chestCm,
    this.thighCm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || hipsCm != null) {
      map['hips_cm'] = Variable<double>(hipsCm);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || thighCm != null) {
      map['thigh_cm'] = Variable<double>(thighCm);
    }
    return map;
  }

  BodyEntriesCompanion toCompanion(bool nullToAbsent) {
    return BodyEntriesCompanion(
      id: Value(id),
      uid: Value(uid),
      date: Value(date),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      hipsCm: hipsCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipsCm),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      thighCm: thighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(thighCm),
    );
  }

  factory BodyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      date: serializer.fromJson<DateTime>(json['date']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      hipsCm: serializer.fromJson<double?>(json['hipsCm']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      thighCm: serializer.fromJson<double?>(json['thighCm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'date': serializer.toJson<DateTime>(date),
      'waistCm': serializer.toJson<double?>(waistCm),
      'hipsCm': serializer.toJson<double?>(hipsCm),
      'chestCm': serializer.toJson<double?>(chestCm),
      'thighCm': serializer.toJson<double?>(thighCm),
    };
  }

  BodyRow copyWith({
    int? id,
    String? uid,
    DateTime? date,
    Value<double?> waistCm = const Value.absent(),
    Value<double?> hipsCm = const Value.absent(),
    Value<double?> chestCm = const Value.absent(),
    Value<double?> thighCm = const Value.absent(),
  }) => BodyRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    date: date ?? this.date,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    hipsCm: hipsCm.present ? hipsCm.value : this.hipsCm,
    chestCm: chestCm.present ? chestCm.value : this.chestCm,
    thighCm: thighCm.present ? thighCm.value : this.thighCm,
  );
  BodyRow copyWithCompanion(BodyEntriesCompanion data) {
    return BodyRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      date: data.date.present ? data.date.value : this.date,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipsCm: data.hipsCm.present ? data.hipsCm.value : this.hipsCm,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      thighCm: data.thighCm.present ? data.thighCm.value : this.thighCm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('thighCm: $thighCm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uid, date, waistCm, hipsCm, chestCm, thighCm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.date == this.date &&
          other.waistCm == this.waistCm &&
          other.hipsCm == this.hipsCm &&
          other.chestCm == this.chestCm &&
          other.thighCm == this.thighCm);
}

class BodyEntriesCompanion extends UpdateCompanion<BodyRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<DateTime> date;
  final Value<double?> waistCm;
  final Value<double?> hipsCm;
  final Value<double?> chestCm;
  final Value<double?> thighCm;
  const BodyEntriesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.date = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.thighCm = const Value.absent(),
  });
  BodyEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required DateTime date,
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.thighCm = const Value.absent(),
  }) : uid = Value(uid),
       date = Value(date);
  static Insertable<BodyRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<DateTime>? date,
    Expression<double>? waistCm,
    Expression<double>? hipsCm,
    Expression<double>? chestCm,
    Expression<double>? thighCm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (date != null) 'date': date,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipsCm != null) 'hips_cm': hipsCm,
      if (chestCm != null) 'chest_cm': chestCm,
      if (thighCm != null) 'thigh_cm': thighCm,
    });
  }

  BodyEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<DateTime>? date,
    Value<double?>? waistCm,
    Value<double?>? hipsCm,
    Value<double?>? chestCm,
    Value<double?>? thighCm,
  }) {
    return BodyEntriesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      date: date ?? this.date,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      chestCm: chestCm ?? this.chestCm,
      thighCm: thighCm ?? this.thighCm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipsCm.present) {
      map['hips_cm'] = Variable<double>(hipsCm.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (thighCm.present) {
      map['thigh_cm'] = Variable<double>(thighCm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('thighCm: $thighCm')
          ..write(')'))
        .toString();
  }
}

class $NoteEntriesTable extends NoteEntries
    with TableInfo<$NoteEntriesTable, NoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fastIdMeta = const VerificationMeta('fastId');
  @override
  late final GeneratedColumn<int> fastId = GeneratedColumn<int>(
    'fast_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, uid, date, content, fastId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('fast_id')) {
      context.handle(
        _fastIdMeta,
        fastId.isAcceptableOrUnknown(data['fast_id']!, _fastIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      fastId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fast_id'],
      ),
    );
  }

  @override
  $NoteEntriesTable createAlias(String alias) {
    return $NoteEntriesTable(attachedDatabase, alias);
  }
}

class NoteRow extends DataClass implements Insertable<NoteRow> {
  final int id;
  final String uid;
  final DateTime date;
  final String content;
  final int? fastId;
  const NoteRow({
    required this.id,
    required this.uid,
    required this.date,
    required this.content,
    this.fastId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['date'] = Variable<DateTime>(date);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || fastId != null) {
      map['fast_id'] = Variable<int>(fastId);
    }
    return map;
  }

  NoteEntriesCompanion toCompanion(bool nullToAbsent) {
    return NoteEntriesCompanion(
      id: Value(id),
      uid: Value(uid),
      date: Value(date),
      content: Value(content),
      fastId: fastId == null && nullToAbsent
          ? const Value.absent()
          : Value(fastId),
    );
  }

  factory NoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      date: serializer.fromJson<DateTime>(json['date']),
      content: serializer.fromJson<String>(json['content']),
      fastId: serializer.fromJson<int?>(json['fastId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'date': serializer.toJson<DateTime>(date),
      'content': serializer.toJson<String>(content),
      'fastId': serializer.toJson<int?>(fastId),
    };
  }

  NoteRow copyWith({
    int? id,
    String? uid,
    DateTime? date,
    String? content,
    Value<int?> fastId = const Value.absent(),
  }) => NoteRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    date: date ?? this.date,
    content: content ?? this.content,
    fastId: fastId.present ? fastId.value : this.fastId,
  );
  NoteRow copyWithCompanion(NoteEntriesCompanion data) {
    return NoteRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      date: data.date.present ? data.date.value : this.date,
      content: data.content.present ? data.content.value : this.content,
      fastId: data.fastId.present ? data.fastId.value : this.fastId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('content: $content, ')
          ..write('fastId: $fastId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uid, date, content, fastId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.date == this.date &&
          other.content == this.content &&
          other.fastId == this.fastId);
}

class NoteEntriesCompanion extends UpdateCompanion<NoteRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<DateTime> date;
  final Value<String> content;
  final Value<int?> fastId;
  const NoteEntriesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.date = const Value.absent(),
    this.content = const Value.absent(),
    this.fastId = const Value.absent(),
  });
  NoteEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required DateTime date,
    required String content,
    this.fastId = const Value.absent(),
  }) : uid = Value(uid),
       date = Value(date),
       content = Value(content);
  static Insertable<NoteRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<DateTime>? date,
    Expression<String>? content,
    Expression<int>? fastId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (date != null) 'date': date,
      if (content != null) 'content': content,
      if (fastId != null) 'fast_id': fastId,
    });
  }

  NoteEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<DateTime>? date,
    Value<String>? content,
    Value<int?>? fastId,
  }) {
    return NoteEntriesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      date: date ?? this.date,
      content: content ?? this.content,
      fastId: fastId ?? this.fastId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (fastId.present) {
      map['fast_id'] = Variable<int>(fastId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('date: $date, ')
          ..write('content: $content, ')
          ..write('fastId: $fastId')
          ..write(')'))
        .toString();
  }
}

class $ConfigEntriesTable extends ConfigEntries
    with TableInfo<$ConfigEntriesTable, ConfigRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfigEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _configKeyMeta = const VerificationMeta(
    'configKey',
  );
  @override
  late final GeneratedColumn<String> configKey = GeneratedColumn<String>(
    'config_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, configKey, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'config_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConfigRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('config_key')) {
      context.handle(
        _configKeyMeta,
        configKey.isAcceptableOrUnknown(data['config_key']!, _configKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_configKeyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConfigRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfigRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      configKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $ConfigEntriesTable createAlias(String alias) {
    return $ConfigEntriesTable(attachedDatabase, alias);
  }
}

class ConfigRow extends DataClass implements Insertable<ConfigRow> {
  final int id;
  final String configKey;
  final String value;
  const ConfigRow({
    required this.id,
    required this.configKey,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['config_key'] = Variable<String>(configKey);
    map['value'] = Variable<String>(value);
    return map;
  }

  ConfigEntriesCompanion toCompanion(bool nullToAbsent) {
    return ConfigEntriesCompanion(
      id: Value(id),
      configKey: Value(configKey),
      value: Value(value),
    );
  }

  factory ConfigRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfigRow(
      id: serializer.fromJson<int>(json['id']),
      configKey: serializer.fromJson<String>(json['configKey']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'configKey': serializer.toJson<String>(configKey),
      'value': serializer.toJson<String>(value),
    };
  }

  ConfigRow copyWith({int? id, String? configKey, String? value}) => ConfigRow(
    id: id ?? this.id,
    configKey: configKey ?? this.configKey,
    value: value ?? this.value,
  );
  ConfigRow copyWithCompanion(ConfigEntriesCompanion data) {
    return ConfigRow(
      id: data.id.present ? data.id.value : this.id,
      configKey: data.configKey.present ? data.configKey.value : this.configKey,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfigRow(')
          ..write('id: $id, ')
          ..write('configKey: $configKey, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, configKey, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfigRow &&
          other.id == this.id &&
          other.configKey == this.configKey &&
          other.value == this.value);
}

class ConfigEntriesCompanion extends UpdateCompanion<ConfigRow> {
  final Value<int> id;
  final Value<String> configKey;
  final Value<String> value;
  const ConfigEntriesCompanion({
    this.id = const Value.absent(),
    this.configKey = const Value.absent(),
    this.value = const Value.absent(),
  });
  ConfigEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String configKey,
    required String value,
  }) : configKey = Value(configKey),
       value = Value(value);
  static Insertable<ConfigRow> custom({
    Expression<int>? id,
    Expression<String>? configKey,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (configKey != null) 'config_key': configKey,
      if (value != null) 'value': value,
    });
  }

  ConfigEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? configKey,
    Value<String>? value,
  }) {
    return ConfigEntriesCompanion(
      id: id ?? this.id,
      configKey: configKey ?? this.configKey,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (configKey.present) {
      map['config_key'] = Variable<String>(configKey.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfigEntriesCompanion(')
          ..write('id: $id, ')
          ..write('configKey: $configKey, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $FeedbackEntriesTable extends FeedbackEntries
    with TableInfo<$FeedbackEntriesTable, FeedbackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedbackEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [id, uid, rating, content, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feedback_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedbackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedbackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedbackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FeedbackEntriesTable createAlias(String alias) {
    return $FeedbackEntriesTable(attachedDatabase, alias);
  }
}

class FeedbackRow extends DataClass implements Insertable<FeedbackRow> {
  final int id;
  final String uid;
  final int rating;
  final String content;
  final DateTime createdAt;
  const FeedbackRow({
    required this.id,
    required this.uid,
    required this.rating,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uid'] = Variable<String>(uid);
    map['rating'] = Variable<int>(rating);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FeedbackEntriesCompanion toCompanion(bool nullToAbsent) {
    return FeedbackEntriesCompanion(
      id: Value(id),
      uid: Value(uid),
      rating: Value(rating),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory FeedbackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedbackRow(
      id: serializer.fromJson<int>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      rating: serializer.fromJson<int>(json['rating']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uid': serializer.toJson<String>(uid),
      'rating': serializer.toJson<int>(rating),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FeedbackRow copyWith({
    int? id,
    String? uid,
    int? rating,
    String? content,
    DateTime? createdAt,
  }) => FeedbackRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    rating: rating ?? this.rating,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  FeedbackRow copyWithCompanion(FeedbackEntriesCompanion data) {
    return FeedbackRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      rating: data.rating.present ? data.rating.value : this.rating,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('rating: $rating, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uid, rating, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedbackRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.rating == this.rating &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class FeedbackEntriesCompanion extends UpdateCompanion<FeedbackRow> {
  final Value<int> id;
  final Value<String> uid;
  final Value<int> rating;
  final Value<String> content;
  final Value<DateTime> createdAt;
  const FeedbackEntriesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.rating = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FeedbackEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String uid,
    required int rating,
    required String content,
    this.createdAt = const Value.absent(),
  }) : uid = Value(uid),
       rating = Value(rating),
       content = Value(content);
  static Insertable<FeedbackRow> custom({
    Expression<int>? id,
    Expression<String>? uid,
    Expression<int>? rating,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (rating != null) 'rating': rating,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FeedbackEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uid,
    Value<int>? rating,
    Value<String>? content,
    Value<DateTime>? createdAt,
  }) {
    return FeedbackEntriesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      rating: rating ?? this.rating,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('rating: $rating, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FastsTable fasts = $FastsTable(this);
  late final $PlansTable plans = $PlansTable(this);
  late final $PlanTemplatesTable planTemplates = $PlanTemplatesTable(this);
  late final $WeightEntriesTable weightEntries = $WeightEntriesTable(this);
  late final $WaterEntriesTable waterEntries = $WaterEntriesTable(this);
  late final $ElectrolyteEntriesTable electrolyteEntries =
      $ElectrolyteEntriesTable(this);
  late final $BloodEntriesTable bloodEntries = $BloodEntriesTable(this);
  late final $BodyEntriesTable bodyEntries = $BodyEntriesTable(this);
  late final $NoteEntriesTable noteEntries = $NoteEntriesTable(this);
  late final $ConfigEntriesTable configEntries = $ConfigEntriesTable(this);
  late final $FeedbackEntriesTable feedbackEntries = $FeedbackEntriesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    fasts,
    plans,
    planTemplates,
    weightEntries,
    waterEntries,
    electrolyteEntries,
    bloodEntries,
    bodyEntries,
    noteEntries,
    configEntries,
    feedbackEntries,
  ];
}

typedef $$FastsTableCreateCompanionBuilder = FastsCompanion Function({
  Value<int> id,
  required String uid,
  required DateTime start,
  Value<DateTime?> end,
  Value<int> targetHours,
  Value<int?> targetMinutes,
  Value<String?> planName,
  Value<String?> note,
  Value<int?> rating,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
});
typedef $$FastsTableUpdateCompanionBuilder = FastsCompanion Function({
  Value<int> id,
  Value<String> uid,
  Value<DateTime> start,
  Value<DateTime?> end,
  Value<int> targetHours,
  Value<int?> targetMinutes,
  Value<String?> planName,
  Value<String?> note,
  Value<int?> rating,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
});

class $$FastsTableFilterComposer extends Composer<_$AppDatabase, $FastsTable> {
  $$FastsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetHours => $composableBuilder(
    column: $table.targetHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planName => $composableBuilder(
    column: $table.planName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FastsTableOrderingComposer
    extends Composer<_$AppDatabase, $FastsTable> {
  $$FastsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetHours => $composableBuilder(
    column: $table.targetHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planName => $composableBuilder(
    column: $table.planName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FastsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FastsTable> {
  $$FastsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<DateTime> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<int> get targetHours => $composableBuilder(
    column: $table.targetHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planName =>
      $composableBuilder(column: $table.planName, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$FastsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FastsTable,
          FastRow,
          $$FastsTableFilterComposer,
          $$FastsTableOrderingComposer,
          $$FastsTableAnnotationComposer,
          $$FastsTableCreateCompanionBuilder,
          $$FastsTableUpdateCompanionBuilder,
          (FastRow, BaseReferences<_$AppDatabase, $FastsTable, FastRow>),
          FastRow,
          PrefetchHooks Function()
        > {
  $$FastsTableTableManager(_$AppDatabase db, $FastsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FastsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FastsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FastsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<DateTime> start = const Value.absent(),
                Value<DateTime?> end = const Value.absent(),
                Value<int> targetHours = const Value.absent(),
                Value<int?> targetMinutes = const Value.absent(),
                Value<String?> planName = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
              }) => FastsCompanion(
                id: id,
                uid: uid,
                start: start,
                end: end,
                targetHours: targetHours,
                targetMinutes: targetMinutes,
                planName: planName,
                note: note,
                rating: rating,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required DateTime start,
                Value<DateTime?> end = const Value.absent(),
                Value<int> targetHours = const Value.absent(),
                Value<int?> targetMinutes = const Value.absent(),
                Value<String?> planName = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
              }) => FastsCompanion.insert(
                id: id,
                uid: uid,
                start: start,
                end: end,
                targetHours: targetHours,
                targetMinutes: targetMinutes,
                planName: planName,
                note: note,
                rating: rating,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FastsTable, FastRow>(table),
                  BaseReferences<_$AppDatabase, $FastsTable, FastRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FastsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FastsTable,
      FastRow,
      $$FastsTableFilterComposer,
      $$FastsTableOrderingComposer,
      $$FastsTableAnnotationComposer,
      $$FastsTableCreateCompanionBuilder,
      $$FastsTableUpdateCompanionBuilder,
      (FastRow, BaseReferences<_$AppDatabase, $FastsTable, FastRow>),
      FastRow,
      PrefetchHooks Function()
    >;
typedef $$PlansTableCreateCompanionBuilder = PlansCompanion Function({
  Value<int> id,
  required String uid,
  required String name,
  Value<int> weeks,
  required DateTime startDate,
  required String daysJson,
  Value<bool> isActive,
  Value<bool?> loopEnabled,
  Value<int?> eatHours,
  Value<String?> cyclePhase,
  Value<DateTime?> cyclePhaseStartedAt,
  Value<DateTime?> cycleNextAt,
  Value<DateTime> createdAt,
});
typedef $$PlansTableUpdateCompanionBuilder = PlansCompanion Function({
  Value<int> id,
  Value<String> uid,
  Value<String> name,
  Value<int> weeks,
  Value<DateTime> startDate,
  Value<String> daysJson,
  Value<bool> isActive,
  Value<bool?> loopEnabled,
  Value<int?> eatHours,
  Value<String?> cyclePhase,
  Value<DateTime?> cyclePhaseStartedAt,
  Value<DateTime?> cycleNextAt,
  Value<DateTime> createdAt,
});

class $$PlansTableFilterComposer extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeks => $composableBuilder(
    column: $table.weeks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get daysJson => $composableBuilder(
    column: $table.daysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get loopEnabled => $composableBuilder(
    column: $table.loopEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eatHours => $composableBuilder(
    column: $table.eatHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cyclePhase => $composableBuilder(
    column: $table.cyclePhase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cyclePhaseStartedAt => $composableBuilder(
    column: $table.cyclePhaseStartedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cycleNextAt => $composableBuilder(
    column: $table.cycleNextAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlansTableOrderingComposer
    extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeks => $composableBuilder(
    column: $table.weeks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get daysJson => $composableBuilder(
    column: $table.daysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get loopEnabled => $composableBuilder(
    column: $table.loopEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eatHours => $composableBuilder(
    column: $table.eatHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cyclePhase => $composableBuilder(
    column: $table.cyclePhase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cyclePhaseStartedAt => $composableBuilder(
    column: $table.cyclePhaseStartedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cycleNextAt => $composableBuilder(
    column: $table.cycleNextAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get weeks =>
      $composableBuilder(column: $table.weeks, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get daysJson =>
      $composableBuilder(column: $table.daysJson, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get loopEnabled => $composableBuilder(
    column: $table.loopEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eatHours =>
      $composableBuilder(column: $table.eatHours, builder: (column) => column);

  GeneratedColumn<String> get cyclePhase => $composableBuilder(
    column: $table.cyclePhase,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cyclePhaseStartedAt => $composableBuilder(
    column: $table.cyclePhaseStartedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cycleNextAt => $composableBuilder(
    column: $table.cycleNextAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlansTable,
          PlanRow,
          $$PlansTableFilterComposer,
          $$PlansTableOrderingComposer,
          $$PlansTableAnnotationComposer,
          $$PlansTableCreateCompanionBuilder,
          $$PlansTableUpdateCompanionBuilder,
          (PlanRow, BaseReferences<_$AppDatabase, $PlansTable, PlanRow>),
          PlanRow,
          PrefetchHooks Function()
        > {
  $$PlansTableTableManager(_$AppDatabase db, $PlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> weeks = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<String> daysJson = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool?> loopEnabled = const Value.absent(),
                Value<int?> eatHours = const Value.absent(),
                Value<String?> cyclePhase = const Value.absent(),
                Value<DateTime?> cyclePhaseStartedAt = const Value.absent(),
                Value<DateTime?> cycleNextAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlansCompanion(
                id: id,
                uid: uid,
                name: name,
                weeks: weeks,
                startDate: startDate,
                daysJson: daysJson,
                isActive: isActive,
                loopEnabled: loopEnabled,
                eatHours: eatHours,
                cyclePhase: cyclePhase,
                cyclePhaseStartedAt: cyclePhaseStartedAt,
                cycleNextAt: cycleNextAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required String name,
                Value<int> weeks = const Value.absent(),
                required DateTime startDate,
                required String daysJson,
                Value<bool> isActive = const Value.absent(),
                Value<bool?> loopEnabled = const Value.absent(),
                Value<int?> eatHours = const Value.absent(),
                Value<String?> cyclePhase = const Value.absent(),
                Value<DateTime?> cyclePhaseStartedAt = const Value.absent(),
                Value<DateTime?> cycleNextAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlansCompanion.insert(
                id: id,
                uid: uid,
                name: name,
                weeks: weeks,
                startDate: startDate,
                daysJson: daysJson,
                isActive: isActive,
                loopEnabled: loopEnabled,
                eatHours: eatHours,
                cyclePhase: cyclePhase,
                cyclePhaseStartedAt: cyclePhaseStartedAt,
                cycleNextAt: cycleNextAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlansTable, PlanRow>(table),
                  BaseReferences<_$AppDatabase, $PlansTable, PlanRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlansTable,
      PlanRow,
      $$PlansTableFilterComposer,
      $$PlansTableOrderingComposer,
      $$PlansTableAnnotationComposer,
      $$PlansTableCreateCompanionBuilder,
      $$PlansTableUpdateCompanionBuilder,
      (PlanRow, BaseReferences<_$AppDatabase, $PlansTable, PlanRow>),
      PlanRow,
      PrefetchHooks Function()
    >;
typedef $$PlanTemplatesTableCreateCompanionBuilder =
    PlanTemplatesCompanion Function({
      Value<int> id,
      required String uid,
      required String name,
      Value<int> weeks,
      required String daysJson,
      Value<int?> fastingHours,
      Value<int?> eatHours,
      Value<String?> description,
      Value<bool?> isLoopEnabled,
      Value<DateTime> createdAt,
    });
typedef $$PlanTemplatesTableUpdateCompanionBuilder =
    PlanTemplatesCompanion Function({
      Value<int> id,
      Value<String> uid,
      Value<String> name,
      Value<int> weeks,
      Value<String> daysJson,
      Value<int?> fastingHours,
      Value<int?> eatHours,
      Value<String?> description,
      Value<bool?> isLoopEnabled,
      Value<DateTime> createdAt,
    });

class $$PlanTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $PlanTemplatesTable> {
  $$PlanTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeks => $composableBuilder(
    column: $table.weeks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get daysJson => $composableBuilder(
    column: $table.daysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fastingHours => $composableBuilder(
    column: $table.fastingHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eatHours => $composableBuilder(
    column: $table.eatHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLoopEnabled => $composableBuilder(
    column: $table.isLoopEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanTemplatesTable> {
  $$PlanTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeks => $composableBuilder(
    column: $table.weeks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get daysJson => $composableBuilder(
    column: $table.daysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fastingHours => $composableBuilder(
    column: $table.fastingHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eatHours => $composableBuilder(
    column: $table.eatHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLoopEnabled => $composableBuilder(
    column: $table.isLoopEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanTemplatesTable> {
  $$PlanTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get weeks =>
      $composableBuilder(column: $table.weeks, builder: (column) => column);

  GeneratedColumn<String> get daysJson =>
      $composableBuilder(column: $table.daysJson, builder: (column) => column);

  GeneratedColumn<int> get fastingHours => $composableBuilder(
    column: $table.fastingHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eatHours =>
      $composableBuilder(column: $table.eatHours, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLoopEnabled => $composableBuilder(
    column: $table.isLoopEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlanTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanTemplatesTable,
          PlanTemplateRow,
          $$PlanTemplatesTableFilterComposer,
          $$PlanTemplatesTableOrderingComposer,
          $$PlanTemplatesTableAnnotationComposer,
          $$PlanTemplatesTableCreateCompanionBuilder,
          $$PlanTemplatesTableUpdateCompanionBuilder,
          (
            PlanTemplateRow,
            BaseReferences<_$AppDatabase, $PlanTemplatesTable, PlanTemplateRow>,
          ),
          PlanTemplateRow,
          PrefetchHooks Function()
        > {
  $$PlanTemplatesTableTableManager(_$AppDatabase db, $PlanTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> weeks = const Value.absent(),
                Value<String> daysJson = const Value.absent(),
                Value<int?> fastingHours = const Value.absent(),
                Value<int?> eatHours = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool?> isLoopEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlanTemplatesCompanion(
                id: id,
                uid: uid,
                name: name,
                weeks: weeks,
                daysJson: daysJson,
                fastingHours: fastingHours,
                eatHours: eatHours,
                description: description,
                isLoopEnabled: isLoopEnabled,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required String name,
                Value<int> weeks = const Value.absent(),
                required String daysJson,
                Value<int?> fastingHours = const Value.absent(),
                Value<int?> eatHours = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool?> isLoopEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlanTemplatesCompanion.insert(
                id: id,
                uid: uid,
                name: name,
                weeks: weeks,
                daysJson: daysJson,
                fastingHours: fastingHours,
                eatHours: eatHours,
                description: description,
                isLoopEnabled: isLoopEnabled,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanTemplatesTable, PlanTemplateRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlanTemplatesTable,
                    PlanTemplateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanTemplatesTable,
      PlanTemplateRow,
      $$PlanTemplatesTableFilterComposer,
      $$PlanTemplatesTableOrderingComposer,
      $$PlanTemplatesTableAnnotationComposer,
      $$PlanTemplatesTableCreateCompanionBuilder,
      $$PlanTemplatesTableUpdateCompanionBuilder,
      (
        PlanTemplateRow,
        BaseReferences<_$AppDatabase, $PlanTemplatesTable, PlanTemplateRow>,
      ),
      PlanTemplateRow,
      PrefetchHooks Function()
    >;
typedef $$WeightEntriesTableCreateCompanionBuilder =
    WeightEntriesCompanion Function({
      Value<int> id,
      required String uid,
      required DateTime date,
      required double value,
      Value<String> unit,
      Value<String> source,
      Value<String?> note,
    });
typedef $$WeightEntriesTableUpdateCompanionBuilder =
    WeightEntriesCompanion Function({
      Value<int> id,
      Value<String> uid,
      Value<DateTime> date,
      Value<double> value,
      Value<String> unit,
      Value<String> source,
      Value<String?> note,
    });

class $$WeightEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightEntriesTable> {
  $$WeightEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$WeightEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeightEntriesTable,
          WeightRow,
          $$WeightEntriesTableFilterComposer,
          $$WeightEntriesTableOrderingComposer,
          $$WeightEntriesTableAnnotationComposer,
          $$WeightEntriesTableCreateCompanionBuilder,
          $$WeightEntriesTableUpdateCompanionBuilder,
          (
            WeightRow,
            BaseReferences<_$AppDatabase, $WeightEntriesTable, WeightRow>,
          ),
          WeightRow,
          PrefetchHooks Function()
        > {
  $$WeightEntriesTableTableManager(_$AppDatabase db, $WeightEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => WeightEntriesCompanion(
                id: id,
                uid: uid,
                date: date,
                value: value,
                unit: unit,
                source: source,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required DateTime date,
                required double value,
                Value<String> unit = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => WeightEntriesCompanion.insert(
                id: id,
                uid: uid,
                date: date,
                value: value,
                unit: unit,
                source: source,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightEntriesTable, WeightRow>(table),
                  BaseReferences<_$AppDatabase, $WeightEntriesTable, WeightRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeightEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeightEntriesTable,
      WeightRow,
      $$WeightEntriesTableFilterComposer,
      $$WeightEntriesTableOrderingComposer,
      $$WeightEntriesTableAnnotationComposer,
      $$WeightEntriesTableCreateCompanionBuilder,
      $$WeightEntriesTableUpdateCompanionBuilder,
      (
        WeightRow,
        BaseReferences<_$AppDatabase, $WeightEntriesTable, WeightRow>,
      ),
      WeightRow,
      PrefetchHooks Function()
    >;
typedef $$WaterEntriesTableCreateCompanionBuilder =
    WaterEntriesCompanion Function({
      Value<int> id,
      required String uid,
      required DateTime date,
      required int amountMl,
    });
typedef $$WaterEntriesTableUpdateCompanionBuilder =
    WaterEntriesCompanion Function({
      Value<int> id,
      Value<String> uid,
      Value<DateTime> date,
      Value<int> amountMl,
    });

class $$WaterEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WaterEntriesTable> {
  $$WaterEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterEntriesTable> {
  $$WaterEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterEntriesTable> {
  $$WaterEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amountMl =>
      $composableBuilder(column: $table.amountMl, builder: (column) => column);
}

class $$WaterEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterEntriesTable,
          WaterRow,
          $$WaterEntriesTableFilterComposer,
          $$WaterEntriesTableOrderingComposer,
          $$WaterEntriesTableAnnotationComposer,
          $$WaterEntriesTableCreateCompanionBuilder,
          $$WaterEntriesTableUpdateCompanionBuilder,
          (
            WaterRow,
            BaseReferences<_$AppDatabase, $WaterEntriesTable, WaterRow>,
          ),
          WaterRow,
          PrefetchHooks Function()
        > {
  $$WaterEntriesTableTableManager(_$AppDatabase db, $WaterEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> amountMl = const Value.absent(),
              }) => WaterEntriesCompanion(
                id: id,
                uid: uid,
                date: date,
                amountMl: amountMl,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required DateTime date,
                required int amountMl,
              }) => WaterEntriesCompanion.insert(
                id: id,
                uid: uid,
                date: date,
                amountMl: amountMl,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WaterEntriesTable, WaterRow>(table),
                  BaseReferences<_$AppDatabase, $WaterEntriesTable, WaterRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterEntriesTable,
      WaterRow,
      $$WaterEntriesTableFilterComposer,
      $$WaterEntriesTableOrderingComposer,
      $$WaterEntriesTableAnnotationComposer,
      $$WaterEntriesTableCreateCompanionBuilder,
      $$WaterEntriesTableUpdateCompanionBuilder,
      (WaterRow, BaseReferences<_$AppDatabase, $WaterEntriesTable, WaterRow>),
      WaterRow,
      PrefetchHooks Function()
    >;
typedef $$ElectrolyteEntriesTableCreateCompanionBuilder =
    ElectrolyteEntriesCompanion Function({
      Value<int> id,
      required String uid,
      required DateTime date,
      Value<int> sodiumMg,
      Value<int> potassiumMg,
      Value<int> magnesiumMg,
    });
typedef $$ElectrolyteEntriesTableUpdateCompanionBuilder =
    ElectrolyteEntriesCompanion Function({
      Value<int> id,
      Value<String> uid,
      Value<DateTime> date,
      Value<int> sodiumMg,
      Value<int> potassiumMg,
      Value<int> magnesiumMg,
    });

class $$ElectrolyteEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ElectrolyteEntriesTable> {
  $$ElectrolyteEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ElectrolyteEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ElectrolyteEntriesTable> {
  $$ElectrolyteEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ElectrolyteEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ElectrolyteEntriesTable> {
  $$ElectrolyteEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get sodiumMg =>
      $composableBuilder(column: $table.sodiumMg, builder: (column) => column);

  GeneratedColumn<int> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => column,
  );
}

class $$ElectrolyteEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ElectrolyteEntriesTable,
          ElectrolyteRow,
          $$ElectrolyteEntriesTableFilterComposer,
          $$ElectrolyteEntriesTableOrderingComposer,
          $$ElectrolyteEntriesTableAnnotationComposer,
          $$ElectrolyteEntriesTableCreateCompanionBuilder,
          $$ElectrolyteEntriesTableUpdateCompanionBuilder,
          (
            ElectrolyteRow,
            BaseReferences<
              _$AppDatabase,
              $ElectrolyteEntriesTable,
              ElectrolyteRow
            >,
          ),
          ElectrolyteRow,
          PrefetchHooks Function()
        > {
  $$ElectrolyteEntriesTableTableManager(
    _$AppDatabase db,
    $ElectrolyteEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ElectrolyteEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ElectrolyteEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ElectrolyteEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> sodiumMg = const Value.absent(),
                Value<int> potassiumMg = const Value.absent(),
                Value<int> magnesiumMg = const Value.absent(),
              }) => ElectrolyteEntriesCompanion(
                id: id,
                uid: uid,
                date: date,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                magnesiumMg: magnesiumMg,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required DateTime date,
                Value<int> sodiumMg = const Value.absent(),
                Value<int> potassiumMg = const Value.absent(),
                Value<int> magnesiumMg = const Value.absent(),
              }) => ElectrolyteEntriesCompanion.insert(
                id: id,
                uid: uid,
                date: date,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                magnesiumMg: magnesiumMg,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ElectrolyteEntriesTable, ElectrolyteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ElectrolyteEntriesTable,
                    ElectrolyteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ElectrolyteEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ElectrolyteEntriesTable,
      ElectrolyteRow,
      $$ElectrolyteEntriesTableFilterComposer,
      $$ElectrolyteEntriesTableOrderingComposer,
      $$ElectrolyteEntriesTableAnnotationComposer,
      $$ElectrolyteEntriesTableCreateCompanionBuilder,
      $$ElectrolyteEntriesTableUpdateCompanionBuilder,
      (
        ElectrolyteRow,
        BaseReferences<_$AppDatabase, $ElectrolyteEntriesTable, ElectrolyteRow>,
      ),
      ElectrolyteRow,
      PrefetchHooks Function()
    >;
typedef $$BloodEntriesTableCreateCompanionBuilder =
    BloodEntriesCompanion Function({
      Value<int> id,
      required String uid,
      required DateTime date,
      Value<double?> glucose,
      Value<double?> ketones,
      Value<String> unit,
    });
typedef $$BloodEntriesTableUpdateCompanionBuilder =
    BloodEntriesCompanion Function({
      Value<int> id,
      Value<String> uid,
      Value<DateTime> date,
      Value<double?> glucose,
      Value<double?> ketones,
      Value<String> unit,
    });

class $$BloodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $BloodEntriesTable> {
  $$BloodEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get glucose => $composableBuilder(
    column: $table.glucose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ketones => $composableBuilder(
    column: $table.ketones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BloodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BloodEntriesTable> {
  $$BloodEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get glucose => $composableBuilder(
    column: $table.glucose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ketones => $composableBuilder(
    column: $table.ketones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BloodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BloodEntriesTable> {
  $$BloodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get glucose =>
      $composableBuilder(column: $table.glucose, builder: (column) => column);

  GeneratedColumn<double> get ketones =>
      $composableBuilder(column: $table.ketones, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);
}

class $$BloodEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BloodEntriesTable,
          BloodRow,
          $$BloodEntriesTableFilterComposer,
          $$BloodEntriesTableOrderingComposer,
          $$BloodEntriesTableAnnotationComposer,
          $$BloodEntriesTableCreateCompanionBuilder,
          $$BloodEntriesTableUpdateCompanionBuilder,
          (
            BloodRow,
            BaseReferences<_$AppDatabase, $BloodEntriesTable, BloodRow>,
          ),
          BloodRow,
          PrefetchHooks Function()
        > {
  $$BloodEntriesTableTableManager(_$AppDatabase db, $BloodEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BloodEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BloodEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BloodEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double?> glucose = const Value.absent(),
                Value<double?> ketones = const Value.absent(),
                Value<String> unit = const Value.absent(),
              }) => BloodEntriesCompanion(
                id: id,
                uid: uid,
                date: date,
                glucose: glucose,
                ketones: ketones,
                unit: unit,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required DateTime date,
                Value<double?> glucose = const Value.absent(),
                Value<double?> ketones = const Value.absent(),
                Value<String> unit = const Value.absent(),
              }) => BloodEntriesCompanion.insert(
                id: id,
                uid: uid,
                date: date,
                glucose: glucose,
                ketones: ketones,
                unit: unit,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BloodEntriesTable, BloodRow>(table),
                  BaseReferences<_$AppDatabase, $BloodEntriesTable, BloodRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BloodEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BloodEntriesTable,
      BloodRow,
      $$BloodEntriesTableFilterComposer,
      $$BloodEntriesTableOrderingComposer,
      $$BloodEntriesTableAnnotationComposer,
      $$BloodEntriesTableCreateCompanionBuilder,
      $$BloodEntriesTableUpdateCompanionBuilder,
      (BloodRow, BaseReferences<_$AppDatabase, $BloodEntriesTable, BloodRow>),
      BloodRow,
      PrefetchHooks Function()
    >;
typedef $$BodyEntriesTableCreateCompanionBuilder =
    BodyEntriesCompanion Function({
      Value<int> id,
      required String uid,
      required DateTime date,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> chestCm,
      Value<double?> thighCm,
    });
typedef $$BodyEntriesTableUpdateCompanionBuilder =
    BodyEntriesCompanion Function({
      Value<int> id,
      Value<String> uid,
      Value<DateTime> date,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> chestCm,
      Value<double?> thighCm,
    });

class $$BodyEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $BodyEntriesTable> {
  $$BodyEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyEntriesTable> {
  $$BodyEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyEntriesTable> {
  $$BodyEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get hipsCm =>
      $composableBuilder(column: $table.hipsCm, builder: (column) => column);

  GeneratedColumn<double> get chestCm =>
      $composableBuilder(column: $table.chestCm, builder: (column) => column);

  GeneratedColumn<double> get thighCm =>
      $composableBuilder(column: $table.thighCm, builder: (column) => column);
}

class $$BodyEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyEntriesTable,
          BodyRow,
          $$BodyEntriesTableFilterComposer,
          $$BodyEntriesTableOrderingComposer,
          $$BodyEntriesTableAnnotationComposer,
          $$BodyEntriesTableCreateCompanionBuilder,
          $$BodyEntriesTableUpdateCompanionBuilder,
          (BodyRow, BaseReferences<_$AppDatabase, $BodyEntriesTable, BodyRow>),
          BodyRow,
          PrefetchHooks Function()
        > {
  $$BodyEntriesTableTableManager(_$AppDatabase db, $BodyEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
              }) => BodyEntriesCompanion(
                id: id,
                uid: uid,
                date: date,
                waistCm: waistCm,
                hipsCm: hipsCm,
                chestCm: chestCm,
                thighCm: thighCm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required DateTime date,
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
              }) => BodyEntriesCompanion.insert(
                id: id,
                uid: uid,
                date: date,
                waistCm: waistCm,
                hipsCm: hipsCm,
                chestCm: chestCm,
                thighCm: thighCm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyEntriesTable, BodyRow>(table),
                  BaseReferences<_$AppDatabase, $BodyEntriesTable, BodyRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyEntriesTable,
      BodyRow,
      $$BodyEntriesTableFilterComposer,
      $$BodyEntriesTableOrderingComposer,
      $$BodyEntriesTableAnnotationComposer,
      $$BodyEntriesTableCreateCompanionBuilder,
      $$BodyEntriesTableUpdateCompanionBuilder,
      (BodyRow, BaseReferences<_$AppDatabase, $BodyEntriesTable, BodyRow>),
      BodyRow,
      PrefetchHooks Function()
    >;
typedef $$NoteEntriesTableCreateCompanionBuilder =
    NoteEntriesCompanion Function({
      Value<int> id,
      required String uid,
      required DateTime date,
      required String content,
      Value<int?> fastId,
    });
typedef $$NoteEntriesTableUpdateCompanionBuilder =
    NoteEntriesCompanion Function({
      Value<int> id,
      Value<String> uid,
      Value<DateTime> date,
      Value<String> content,
      Value<int?> fastId,
    });

class $$NoteEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $NoteEntriesTable> {
  $$NoteEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fastId => $composableBuilder(
    column: $table.fastId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteEntriesTable> {
  $$NoteEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fastId => $composableBuilder(
    column: $table.fastId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteEntriesTable> {
  $$NoteEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get fastId =>
      $composableBuilder(column: $table.fastId, builder: (column) => column);
}

class $$NoteEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteEntriesTable,
          NoteRow,
          $$NoteEntriesTableFilterComposer,
          $$NoteEntriesTableOrderingComposer,
          $$NoteEntriesTableAnnotationComposer,
          $$NoteEntriesTableCreateCompanionBuilder,
          $$NoteEntriesTableUpdateCompanionBuilder,
          (NoteRow, BaseReferences<_$AppDatabase, $NoteEntriesTable, NoteRow>),
          NoteRow,
          PrefetchHooks Function()
        > {
  $$NoteEntriesTableTableManager(_$AppDatabase db, $NoteEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int?> fastId = const Value.absent(),
              }) => NoteEntriesCompanion(
                id: id,
                uid: uid,
                date: date,
                content: content,
                fastId: fastId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required DateTime date,
                required String content,
                Value<int?> fastId = const Value.absent(),
              }) => NoteEntriesCompanion.insert(
                id: id,
                uid: uid,
                date: date,
                content: content,
                fastId: fastId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteEntriesTable, NoteRow>(table),
                  BaseReferences<_$AppDatabase, $NoteEntriesTable, NoteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteEntriesTable,
      NoteRow,
      $$NoteEntriesTableFilterComposer,
      $$NoteEntriesTableOrderingComposer,
      $$NoteEntriesTableAnnotationComposer,
      $$NoteEntriesTableCreateCompanionBuilder,
      $$NoteEntriesTableUpdateCompanionBuilder,
      (NoteRow, BaseReferences<_$AppDatabase, $NoteEntriesTable, NoteRow>),
      NoteRow,
      PrefetchHooks Function()
    >;
typedef $$ConfigEntriesTableCreateCompanionBuilder =
    ConfigEntriesCompanion Function({
      Value<int> id,
      required String configKey,
      required String value,
    });
typedef $$ConfigEntriesTableUpdateCompanionBuilder =
    ConfigEntriesCompanion Function({
      Value<int> id,
      Value<String> configKey,
      Value<String> value,
    });

class $$ConfigEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ConfigEntriesTable> {
  $$ConfigEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configKey => $composableBuilder(
    column: $table.configKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConfigEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ConfigEntriesTable> {
  $$ConfigEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configKey => $composableBuilder(
    column: $table.configKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConfigEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConfigEntriesTable> {
  $$ConfigEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get configKey =>
      $composableBuilder(column: $table.configKey, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$ConfigEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConfigEntriesTable,
          ConfigRow,
          $$ConfigEntriesTableFilterComposer,
          $$ConfigEntriesTableOrderingComposer,
          $$ConfigEntriesTableAnnotationComposer,
          $$ConfigEntriesTableCreateCompanionBuilder,
          $$ConfigEntriesTableUpdateCompanionBuilder,
          (
            ConfigRow,
            BaseReferences<_$AppDatabase, $ConfigEntriesTable, ConfigRow>,
          ),
          ConfigRow,
          PrefetchHooks Function()
        > {
  $$ConfigEntriesTableTableManager(_$AppDatabase db, $ConfigEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConfigEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConfigEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConfigEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> configKey = const Value.absent(),
                Value<String> value = const Value.absent(),
              }) => ConfigEntriesCompanion(
                id: id,
                configKey: configKey,
                value: value,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String configKey,
                required String value,
              }) => ConfigEntriesCompanion.insert(
                id: id,
                configKey: configKey,
                value: value,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConfigEntriesTable, ConfigRow>(table),
                  BaseReferences<_$AppDatabase, $ConfigEntriesTable, ConfigRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfigEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConfigEntriesTable,
      ConfigRow,
      $$ConfigEntriesTableFilterComposer,
      $$ConfigEntriesTableOrderingComposer,
      $$ConfigEntriesTableAnnotationComposer,
      $$ConfigEntriesTableCreateCompanionBuilder,
      $$ConfigEntriesTableUpdateCompanionBuilder,
      (
        ConfigRow,
        BaseReferences<_$AppDatabase, $ConfigEntriesTable, ConfigRow>,
      ),
      ConfigRow,
      PrefetchHooks Function()
    >;
typedef $$FeedbackEntriesTableCreateCompanionBuilder =
    FeedbackEntriesCompanion Function({
      Value<int> id,
      required String uid,
      required int rating,
      required String content,
      Value<DateTime> createdAt,
    });
typedef $$FeedbackEntriesTableUpdateCompanionBuilder =
    FeedbackEntriesCompanion Function({
      Value<int> id,
      Value<String> uid,
      Value<int> rating,
      Value<String> content,
      Value<DateTime> createdAt,
    });

class $$FeedbackEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedbackEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedbackEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedbackEntriesTable> {
  $$FeedbackEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FeedbackEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedbackEntriesTable,
          FeedbackRow,
          $$FeedbackEntriesTableFilterComposer,
          $$FeedbackEntriesTableOrderingComposer,
          $$FeedbackEntriesTableAnnotationComposer,
          $$FeedbackEntriesTableCreateCompanionBuilder,
          $$FeedbackEntriesTableUpdateCompanionBuilder,
          (
            FeedbackRow,
            BaseReferences<_$AppDatabase, $FeedbackEntriesTable, FeedbackRow>,
          ),
          FeedbackRow,
          PrefetchHooks Function()
        > {
  $$FeedbackEntriesTableTableManager(
    _$AppDatabase db,
    $FeedbackEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedbackEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedbackEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedbackEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FeedbackEntriesCompanion(
                id: id,
                uid: uid,
                rating: rating,
                content: content,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uid,
                required int rating,
                required String content,
                Value<DateTime> createdAt = const Value.absent(),
              }) => FeedbackEntriesCompanion.insert(
                id: id,
                uid: uid,
                rating: rating,
                content: content,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeedbackEntriesTable, FeedbackRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FeedbackEntriesTable,
                    FeedbackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedbackEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedbackEntriesTable,
      FeedbackRow,
      $$FeedbackEntriesTableFilterComposer,
      $$FeedbackEntriesTableOrderingComposer,
      $$FeedbackEntriesTableAnnotationComposer,
      $$FeedbackEntriesTableCreateCompanionBuilder,
      $$FeedbackEntriesTableUpdateCompanionBuilder,
      (
        FeedbackRow,
        BaseReferences<_$AppDatabase, $FeedbackEntriesTable, FeedbackRow>,
      ),
      FeedbackRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FastsTableTableManager get fasts =>
      $$FastsTableTableManager(_db, _db.fasts);
  $$PlansTableTableManager get plans =>
      $$PlansTableTableManager(_db, _db.plans);
  $$PlanTemplatesTableTableManager get planTemplates =>
      $$PlanTemplatesTableTableManager(_db, _db.planTemplates);
  $$WeightEntriesTableTableManager get weightEntries =>
      $$WeightEntriesTableTableManager(_db, _db.weightEntries);
  $$WaterEntriesTableTableManager get waterEntries =>
      $$WaterEntriesTableTableManager(_db, _db.waterEntries);
  $$ElectrolyteEntriesTableTableManager get electrolyteEntries =>
      $$ElectrolyteEntriesTableTableManager(_db, _db.electrolyteEntries);
  $$BloodEntriesTableTableManager get bloodEntries =>
      $$BloodEntriesTableTableManager(_db, _db.bloodEntries);
  $$BodyEntriesTableTableManager get bodyEntries =>
      $$BodyEntriesTableTableManager(_db, _db.bodyEntries);
  $$NoteEntriesTableTableManager get noteEntries =>
      $$NoteEntriesTableTableManager(_db, _db.noteEntries);
  $$ConfigEntriesTableTableManager get configEntries =>
      $$ConfigEntriesTableTableManager(_db, _db.configEntries);
  $$FeedbackEntriesTableTableManager get feedbackEntries =>
      $$FeedbackEntriesTableTableManager(_db, _db.feedbackEntries);
}
