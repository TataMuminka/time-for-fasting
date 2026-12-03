import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../db/app_database.dart';
import '../db/mappers.dart';
import '../models/models.dart';
import '../repositories/settings_repository.dart';

class BackupException implements Exception {
  BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackupSummary {
  const BackupSummary({
    required this.exportedAt,
    required this.fasts,
    required this.plans,
    required this.weights,
    required this.blood,
    required this.body,
    required this.notes,
    required this.water,
    required this.electrolytes,
  });

  final DateTime? exportedAt;
  final int fasts;
  final int plans;
  final int weights;
  final int blood;
  final int body;
  final int notes;
  final int water;
  final int electrolytes;

  int get total =>
      fasts + plans + weights + blood + body + notes + water + electrolytes;
}

/// Local, offline backup of all database tables and shared preferences.
/// The JSON format is versioned so future migrations can stay compatible.
class BackupService {
  BackupService(this._db, this._settings);

  final AppDatabase _db;
  final SettingsRepository _settings;

  static const format = 'czas_na_post_backup';
  static const formatVersion = 1;
  static const maxFileBytes = 50 * 1024 * 1024;

  /// A 50 MB file of empty objects would still be hundreds of thousands of
  /// inserts; reject it before touching the database.
  static const maxRecords = 200000;

  Future<Map<String, dynamic>> buildBackup() async {
    final fasts = (await _db.select(_db.fasts).get()).map(fastFromRow);
    final plans = (await _db.select(_db.plans).get()).map(planFromRow);
    final templates = (await _db.select(_db.planTemplates).get()).map(
      planTemplateFromRow,
    );
    final weights = (await _db.select(_db.weightEntries).get()).map(
      weightFromRow,
    );
    final water = (await _db.select(_db.waterEntries).get()).map(waterFromRow);
    final electrolytes = (await _db.select(_db.electrolyteEntries).get()).map(
      electrolyteFromRow,
    );
    final blood = (await _db.select(_db.bloodEntries).get()).map(bloodFromRow);
    final body = (await _db.select(_db.bodyEntries).get()).map(bodyFromRow);
    final notes = (await _db.select(_db.noteEntries).get()).map(noteFromRow);
    final config = (await _db.select(_db.configEntries).get()).map(configFromRow);
    final feedback = (await _db.select(_db.feedbackEntries).get()).map(
      feedbackFromRow,
    );

    return {
      'format': format,
      'version': formatVersion,
      'app': 'Czas na Post',
      'exported_at': DateTime.now().toIso8601String(),
      'settings': _settings.snapshot(),
      'data': {
        'fasts': fasts.map(_fastToJson).toList(),
        'plans': plans.map(_planToJson).toList(),
        'plan_templates': templates.map(_planTemplateToJson).toList(),
        'weights': weights.map(_weightToJson).toList(),
        'water': water.map(_waterToJson).toList(),
        'electrolytes': electrolytes.map(_electrolyteToJson).toList(),
        'blood': blood.map(_bloodToJson).toList(),
        'body': body.map(_bodyToJson).toList(),
        'notes': notes.map(_noteToJson).toList(),
        'config': config.map(_configToJson).toList(),
        'feedback': feedback.map(_feedbackToJson).toList(),
      },
    };
  }

  /// File name suggested in the save dialog and used for the shared copy.
  String suggestedFileName([DateTime? now]) {
    final stamp = now ?? DateTime.now();
    return 'Czas-na-Post-backup-'
        '${stamp.year}${_two(stamp.month)}${_two(stamp.day)}-'
        '${_two(stamp.hour)}${_two(stamp.minute)}.json';
  }

  /// The whole backup as UTF-8 JSON, ready for a system save dialog. Writing it
  /// this way keeps the file on the phone instead of forcing a share.
  Future<Uint8List> buildBackupBytes() async =>
      Uint8List.fromList(utf8.encode(jsonEncode(await buildBackup())));

  Future<File> writeBackupFile() async {
    final directory = await getTemporaryDirectory();
    final file = File(p.join(directory.path, suggestedFileName()));
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(await buildBackup()),
      flush: true,
    );
    return file;
  }

  Future<BackupSummary> importFile(File file) async {
    final length = await file.length();
    if (length > maxFileBytes) {
      throw BackupException('Plik backupu jest za duży (limit 50 MB).');
    }
    return importBytes(await file.readAsBytes());
  }

  Future<BackupSummary> importBytes(List<int> bytes) async {
    if (bytes.length > maxFileBytes) {
      throw BackupException('Plik backupu jest za duży (limit 50 MB).');
    }
    final String raw;
    try {
      raw = utf8.decode(bytes);
    } on FormatException {
      throw BackupException('Plik nie jest poprawnym tekstem UTF-8.');
    }
    return _importRaw(raw);
  }

  Future<BackupSummary> _importRaw(String raw) async {
    final dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw BackupException('To nie jest poprawny plik JSON.');
    }
    if (decoded is! Map) {
      throw BackupException('Nieprawidłowy format backupu.');
    }
    final map = Map<String, dynamic>.from(decoded);
    if (map['format'] != format) {
      throw BackupException('To nie jest backup aplikacji Czas na Post.');
    }
    final version = _int(map['version'], 0);
    if (version < 1 || version > formatVersion) {
      throw BackupException('Nieobsługiwana wersja backupu: $version.');
    }
    final dataRaw = map['data'];
    if (dataRaw is! Map) {
      throw BackupException('Backup nie zawiera sekcji danych.');
    }
    final data = Map<String, dynamic>.from(dataRaw);

    final fasts = _list(data['fasts']).map(_fastFromJson).toList();
    final plans = _list(data['plans']).map(_planFromJson).toList();
    final templates = _list(data['plan_templates'])
        .map(_planTemplateFromJson)
        .toList();
    final weights = _list(data['weights']).map(_weightFromJson).toList();
    final water = _list(data['water']).map(_waterFromJson).toList();
    final electrolytes = _list(data['electrolytes'])
        .map(_electrolyteFromJson)
        .toList();
    final blood = _list(data['blood']).map(_bloodFromJson).toList();
    final body = _list(data['body']).map(_bodyFromJson).toList();
    final notes = _list(data['notes']).map(_noteFromJson).toList();
    final config = _list(data['config']).map(_configFromJson).toList();
    final feedback = _list(data['feedback']).map(_feedbackFromJson).toList();

    final total =
        fasts.length +
        plans.length +
        templates.length +
        weights.length +
        water.length +
        electrolytes.length +
        blood.length +
        body.length +
        notes.length +
        config.length +
        feedback.length;
    if (total > maxRecords) {
      throw BackupException(
        'Plik backupu zawiera zbyt wiele rekordów ($total, limit $maxRecords).',
      );
    }
    _requireValidIds('fasts', fasts.map((entry) => entry.uid));
    _requireValidIds('plans', plans.map((entry) => entry.uid));
    _requireValidIds('plan_templates', templates.map((entry) => entry.uid));
    _requireValidIds('weights', weights.map((entry) => entry.uid));
    _requireValidIds('water', water.map((entry) => entry.uid));
    _requireValidIds('electrolytes', electrolytes.map((entry) => entry.uid));
    _requireValidIds('blood', blood.map((entry) => entry.uid));
    _requireValidIds('body', body.map((entry) => entry.uid));
    _requireValidIds('notes', notes.map((entry) => entry.uid));
    _requireValidIds('config', config.map((entry) => entry.key));
    _requireValidIds('feedback', feedback.map((entry) => entry.uid));

    // IDs from the file must not be reused: SQLite would either collide with
    // existing rows or leave gaps. Insert everything with id 0 and keep the
    // stable `uid` fields instead; only notes need their `fastId` remapped to
    // the newly assigned ids.
    await _db.transaction(() async {
      await _db.delete(_db.fasts).go();
      await _db.delete(_db.plans).go();
      await _db.delete(_db.planTemplates).go();
      await _db.delete(_db.weightEntries).go();
      await _db.delete(_db.waterEntries).go();
      await _db.delete(_db.electrolyteEntries).go();
      await _db.delete(_db.bloodEntries).go();
      await _db.delete(_db.bodyEntries).go();
      await _db.delete(_db.noteEntries).go();
      await _db.delete(_db.configEntries).go();
      await _db.delete(_db.feedbackEntries).go();

      // Ids from the file must not be reused: let SQLite assign new ones and
      // keep note links through the remap, the same way the migration does.
      final fastIdMap = <int, int>{};
      for (final fast in fasts) {
        final oldId = fast.id;
        fast.id = 0;
        final newId = await _db.into(_db.fasts).insert(fastInsert(fast));
        if (oldId != 0) fastIdMap[oldId] = newId;
      }

      for (final note in notes) {
        note.id = 0;
        final oldFastId = note.fastId;
        note.fastId = oldFastId == null ? null : fastIdMap[oldFastId];
        await _db.into(_db.noteEntries).insert(noteInsert(note));
      }

      for (final plan in plans) {
        plan.id = 0;
        await _db.into(_db.plans).insert(planInsert(plan));
      }
      for (final template in templates) {
        template.id = 0;
        await _db.into(_db.planTemplates).insert(planTemplateInsert(template));
      }
      for (final entry in weights) {
        entry.id = 0;
        await _db.into(_db.weightEntries).insert(weightInsert(entry));
      }
      for (final entry in water) {
        entry.id = 0;
        await _db.into(_db.waterEntries).insert(waterInsert(entry));
      }
      for (final entry in electrolytes) {
        entry.id = 0;
        await _db.into(_db.electrolyteEntries).insert(electrolyteInsert(entry));
      }
      for (final entry in blood) {
        entry.id = 0;
        await _db.into(_db.bloodEntries).insert(bloodInsert(entry));
      }
      for (final entry in body) {
        entry.id = 0;
        await _db.into(_db.bodyEntries).insert(bodyInsert(entry));
      }
      for (final entry in config) {
        entry.id = 0;
        await _db.into(_db.configEntries).insert(configInsert(entry));
      }
      for (final entry in feedback) {
        entry.id = 0;
        await _db.into(_db.feedbackEntries).insert(feedbackInsert(entry));
      }
    });

    final settings = map['settings'];
    if (settings is Map) {
      await _settings.replaceAll(Map<String, Object?>.from(settings));
    }

    return BackupSummary(
      exportedAt: DateTime.tryParse(_str(map['exported_at'])),
      fasts: fasts.length,
      plans: plans.length,
      weights: weights.length,
      blood: blood.length,
      body: body.length,
      notes: notes.length,
      water: water.length,
      electrolytes: electrolytes.length,
    );
  }

  /// Rejects empty and repeated identifiers before any row is written; SQLite
  /// would otherwise report a raw constraint error to the user.
  static void _requireValidIds(String section, Iterable<String> ids) {
    final seen = <String>{};
    for (final id in ids) {
      if (id.trim().isEmpty || !seen.add(id)) {
        throw BackupException(
          'Plik backupu jest uszkodzony: pusty lub powtórzony identyfikator '
          'w sekcji "$section".',
        );
      }
    }
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  static List<Map<String, dynamic>> _list(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((entry) => Map<String, dynamic>.from(entry))
        .toList();
  }

  static int _int(Object? value, [int fallback = 0]) =>
      value is num ? value.toInt() : fallback;

  static double _double(Object? value, [double fallback = 0]) =>
      value is num ? value.toDouble() : fallback;

  static double? _doubleOrNull(Object? value) =>
      value is num ? value.toDouble() : null;

  static String _str(Object? value, [String fallback = '']) =>
      value is String ? value : fallback;

  static String? _strOrNull(Object? value) => value is String ? value : null;

  static DateTime _date(Object? value, [DateTime? fallback]) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    return fallback ?? DateTime.now();
  }

  static DateTime? _dateOrNull(Object? value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static Map<String, dynamic> _fastToJson(Fast entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'start': entry.start.toIso8601String(),
    'end': entry.end?.toIso8601String(),
    'targetHours': entry.targetHours,
    'targetMinutes': entry.targetMinutes,
    'planName': entry.planName,
    'note': entry.note,
    'rating': entry.rating,
    'createdAt': entry.createdAt.toIso8601String(),
    'updatedAt': entry.updatedAt.toIso8601String(),
    'deletedAt': entry.deletedAt?.toIso8601String(),
  };

  static Fast _fastFromJson(Map<String, dynamic> json) => Fast(
    id: _int(json['id']),
    uid: _str(json['uid']),
    start: _date(json['start']),
    end: _dateOrNull(json['end']),
    targetHours: _int(json['targetHours'], 16),
    targetMinutes: json['targetMinutes'] is num
        ? (json['targetMinutes'] as num).toInt()
        : null,
    planName: _strOrNull(json['planName']),
    note: _strOrNull(json['note']),
    rating: json['rating'] is num ? (json['rating'] as num).toInt() : null,
    createdAt: _dateOrNull(json['createdAt']),
    updatedAt: _dateOrNull(json['updatedAt']),
    deletedAt: _dateOrNull(json['deletedAt']),
  );

  static Map<String, dynamic> _planToJson(Plan entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'name': entry.name,
    'weeks': entry.weeks,
    'startDate': entry.startDate.toIso8601String(),
    'daysJson': entry.daysJson,
    'isActive': entry.isActive,
    'loopEnabled': entry.loopEnabled,
    'eatHours': entry.eatHours,
    'cyclePhase': entry.cyclePhase,
    'cyclePhaseStartedAt': entry.cyclePhaseStartedAt?.toIso8601String(),
    'cycleNextAt': entry.cycleNextAt?.toIso8601String(),
    'createdAt': entry.createdAt.toIso8601String(),
  };

  static Plan _planFromJson(Map<String, dynamic> json) => Plan(
    id: _int(json['id']),
    uid: _str(json['uid']),
    name: _str(json['name']),
    weeks: _int(json['weeks'], 1),
    startDate: _date(json['startDate']),
    daysJson: _str(json['daysJson'], '[]'),
    isActive: json['isActive'] == true,
    loopEnabled: json['loopEnabled'] is bool
        ? json['loopEnabled'] as bool
        : null,
    eatHours: json['eatHours'] is num
        ? (json['eatHours'] as num).toInt()
        : null,
    cyclePhase: _strOrNull(json['cyclePhase']),
    cyclePhaseStartedAt: _dateOrNull(json['cyclePhaseStartedAt']),
    cycleNextAt: _dateOrNull(json['cycleNextAt']),
    createdAt: _dateOrNull(json['createdAt']),
  );

  static Map<String, dynamic> _planTemplateToJson(PlanTemplate entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'name': entry.name,
    'weeks': entry.weeks,
    'daysJson': entry.daysJson,
    'fastingHours': entry.fastingHours,
    'eatHours': entry.eatHours,
    'description': entry.description,
    'isLoopEnabled': entry.isLoopEnabled,
    'createdAt': entry.createdAt.toIso8601String(),
  };

  static PlanTemplate _planTemplateFromJson(Map<String, dynamic> json) =>
      PlanTemplate(
        id: _int(json['id']),
        uid: _str(json['uid']),
        name: _str(json['name']),
        weeks: _int(json['weeks'], 1),
        daysJson: _str(json['daysJson'], '[]'),
        fastingHours: json['fastingHours'] is num
            ? (json['fastingHours'] as num).toInt()
            : null,
        eatHours: json['eatHours'] is num
            ? (json['eatHours'] as num).toInt()
            : null,
        description: _strOrNull(json['description']),
        isLoopEnabled: json['isLoopEnabled'] is bool
            ? json['isLoopEnabled'] as bool
            : null,
        createdAt: _dateOrNull(json['createdAt']),
      );

  static Map<String, dynamic> _weightToJson(WeightEntry entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'date': entry.date.toIso8601String(),
    'value': entry.value,
    'unit': entry.unit,
    'source': entry.source,
    'note': entry.note,
  };

  static WeightEntry _weightFromJson(Map<String, dynamic> json) => WeightEntry(
    id: _int(json['id']),
    uid: _str(json['uid']),
    date: _date(json['date']),
    value: _double(json['value']),
    unit: _str(json['unit'], 'kg'),
    source: _str(json['source'], 'manual'),
    note: _strOrNull(json['note']),
  );

  static Map<String, dynamic> _waterToJson(WaterEntry entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'date': entry.date.toIso8601String(),
    'amountMl': entry.amountMl,
  };

  static WaterEntry _waterFromJson(Map<String, dynamic> json) => WaterEntry(
    id: _int(json['id']),
    uid: _str(json['uid']),
    date: _date(json['date']),
    amountMl: _int(json['amountMl']),
  );

  static Map<String, dynamic> _electrolyteToJson(ElectrolyteEntry entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'date': entry.date.toIso8601String(),
    'sodiumMg': entry.sodiumMg,
    'potassiumMg': entry.potassiumMg,
    'magnesiumMg': entry.magnesiumMg,
  };

  static ElectrolyteEntry _electrolyteFromJson(Map<String, dynamic> json) =>
      ElectrolyteEntry(
        id: _int(json['id']),
        uid: _str(json['uid']),
        date: _date(json['date']),
        sodiumMg: _int(json['sodiumMg']),
        potassiumMg: _int(json['potassiumMg']),
        magnesiumMg: _int(json['magnesiumMg']),
      );

  static Map<String, dynamic> _bloodToJson(BloodEntry entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'date': entry.date.toIso8601String(),
    'glucose': entry.glucose,
    'ketones': entry.ketones,
    'unit': entry.unit,
  };

  static BloodEntry _bloodFromJson(Map<String, dynamic> json) => BloodEntry(
    id: _int(json['id']),
    uid: _str(json['uid']),
    date: _date(json['date']),
    glucose: _doubleOrNull(json['glucose']),
    ketones: _doubleOrNull(json['ketones']),
    unit: _str(json['unit'], 'mg/dL'),
  );

  static Map<String, dynamic> _bodyToJson(BodyEntry entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'date': entry.date.toIso8601String(),
    'waistCm': entry.waistCm,
    'hipsCm': entry.hipsCm,
    'chestCm': entry.chestCm,
    'thighCm': entry.thighCm,
  };

  static BodyEntry _bodyFromJson(Map<String, dynamic> json) => BodyEntry(
    id: _int(json['id']),
    uid: _str(json['uid']),
    date: _date(json['date']),
    waistCm: _doubleOrNull(json['waistCm']),
    hipsCm: _doubleOrNull(json['hipsCm']),
    chestCm: _doubleOrNull(json['chestCm']),
    thighCm: _doubleOrNull(json['thighCm']),
  );

  static Map<String, dynamic> _noteToJson(NoteEntry entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'date': entry.date.toIso8601String(),
    'text': entry.text,
    'fastId': entry.fastId,
  };

  static NoteEntry _noteFromJson(Map<String, dynamic> json) => NoteEntry(
    id: _int(json['id']),
    uid: _str(json['uid']),
    date: _date(json['date']),
    text: _str(json['text']),
    fastId: json['fastId'] is num ? (json['fastId'] as num).toInt() : null,
  );

  static Map<String, dynamic> _configToJson(ConfigEntry entry) => {
    'id': entry.id,
    'key': entry.key,
    'value': entry.value,
  };

  static ConfigEntry _configFromJson(Map<String, dynamic> json) => ConfigEntry(
    id: _int(json['id']),
    key: _str(json['key']),
    value: _str(json['value']),
  );

  static Map<String, dynamic> _feedbackToJson(FeedbackEntry entry) => {
    'id': entry.id,
    'uid': entry.uid,
    'rating': entry.rating,
    'text': entry.text,
    'createdAt': entry.createdAt.toIso8601String(),
  };

  static FeedbackEntry _feedbackFromJson(Map<String, dynamic> json) =>
      FeedbackEntry(
        id: _int(json['id']),
        uid: _str(json['uid']),
        rating: _int(json['rating']),
        text: _str(json['text']),
        createdAt: _dateOrNull(json['createdAt']),
      );
}
