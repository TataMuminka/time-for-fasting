import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/models.dart';
import '../../data/db/repositories.dart';

class TrackingController extends ChangeNotifier {
  TrackingController(this._repository);

  final TrackingRepository _repository;
  static const _uuid = Uuid();

  List<WeightEntry> weights = [];
  List<WaterEntry> water = [];
  List<ElectrolyteEntry> electrolytes = [];
  List<BloodEntry> blood = [];
  List<BodyEntry> body = [];
  List<NoteEntry> notes = [];

  Future<void> init() async => reload();

  void reload() {
    weights = _repository.weights();
    water = _repository.water();
    electrolytes = _repository.electrolytes();
    blood = _repository.blood();
    body = _repository.body();
    notes = _repository.notes();
    notifyListeners();
  }

  WeightEntry? get latestWeight => weights.firstOrNull;
  BloodEntry? get latestBlood => blood.firstOrNull;
  BodyEntry? get latestBody => body.firstOrNull;
  int get waterTodayMl => _repository.waterTodayMl();

  Future<void> addWeight(double value, {String? note, DateTime? date}) async {
    await _repository.addWeight(
      WeightEntry(
        uid: _uuid.v4(),
        date: date ?? DateTime.now(),
        value: value,
        note: note,
      ),
    );
    reload();
  }

  Future<void> addWater({int amountMl = 250}) async {
    await _repository.addWater(
      WaterEntry(uid: _uuid.v4(), date: DateTime.now(), amountMl: amountMl),
    );
    reload();
  }

  Future<void> addElectrolyte({
    int sodiumMg = 0,
    int potassiumMg = 0,
    int magnesiumMg = 0,
  }) async {
    await _repository.addElectrolyte(
      ElectrolyteEntry(
        uid: _uuid.v4(),
        date: DateTime.now(),
        sodiumMg: sodiumMg,
        potassiumMg: potassiumMg,
        magnesiumMg: magnesiumMg,
      ),
    );
    reload();
  }

  Future<void> addBlood({
    double? glucose,
    double? ketones,
    DateTime? date,
  }) async {
    await _repository.addBlood(
      BloodEntry(
        uid: _uuid.v4(),
        date: date ?? DateTime.now(),
        glucose: glucose,
        ketones: ketones,
      ),
    );
    reload();
  }

  Future<void> addBody({
    double? waistCm,
    double? hipsCm,
    double? chestCm,
    double? thighCm,
  }) async {
    await _repository.addBody(
      BodyEntry(
        uid: _uuid.v4(),
        date: DateTime.now(),
        waistCm: waistCm,
        hipsCm: hipsCm,
        chestCm: chestCm,
        thighCm: thighCm,
      ),
    );
    reload();
  }

  Future<void> addNote(String text, {int? fastId, DateTime? date}) async {
    await _repository.addNote(
      NoteEntry(
        uid: _uuid.v4(),
        date: date ?? DateTime.now(),
        text: text,
        fastId: fastId,
      ),
    );
    reload();
  }

  Future<void> deleteWeight(WeightEntry entry) async {
    await _repository.deleteWeight(entry);
    reload();
  }

  Future<void> deleteWater(WaterEntry entry) async {
    await _repository.deleteWater(entry);
    reload();
  }

  Future<void> deleteElectrolyte(ElectrolyteEntry entry) async {
    await _repository.deleteElectrolyte(entry);
    reload();
  }

  Future<void> deleteBlood(BloodEntry entry) async {
    await _repository.deleteBlood(entry);
    reload();
  }

  Future<void> deleteBody(BodyEntry entry) async {
    await _repository.deleteBody(entry);
    reload();
  }

  Future<void> deleteNote(NoteEntry entry) async {
    await _repository.deleteNote(entry);
    reload();
  }
}
