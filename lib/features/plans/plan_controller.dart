import 'package:collection/collection.dart';

import 'dart:convert';

import 'package:flutter/material.dart';

import '../../data/models/models.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/db/repositories.dart';
import 'programs.dart';

class PlanController extends ChangeNotifier {
  PlanController(this._repository, this._templateRepository, this._settings);

  final PlanRepository _repository;
  final PlanTemplateRepository _templateRepository;
  final SettingsRepository _settings;

  Plan? activePlan;
  List<Plan> plans = [];
  List<PlanTemplate> templates = [];

  Future<void> init() async {
    activePlan = _repository.active();
    plans = _repository.all();
    templates = _templateRepository.all();
    notifyListeners();
  }

  Program? get activeProgram {
    final plan = activePlan;
    if (plan == null) return null;
    return Programs.all
        .where((program) => program.name == plan.name)
        .firstOrNull;
  }

  List<ProgramDay> get activeWeek {
    final plan = activePlan;
    if (plan == null) return const [];
    final dynamic decoded;
    try {
      decoded = jsonDecode(plan.daysJson);
    } on FormatException {
      return const [];
    }
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((entry) => ProgramDay.fromJson(Map<String, dynamic>.from(entry)))
        .toList();
  }

  int get targetHours {
    if (activePlan == null) return 0;
    final week = activeWeek;
    if (week.isEmpty) return 0;
    final firstActive = week.firstWhere(
      (day) => !day.isRestDay,
      orElse: () => week.first,
    );
    return firstActive.fastHours;
  }

  Future<void> startProgram(Program program) async {
    await _repository.deactivateAll();
    final plan = Plan(
      uid: '${program.id}-${DateTime.now().millisecondsSinceEpoch}',
      name: program.name,
      weeks: (program.durationDays / 7).ceil(),
      startDate: DateTime.now(),
      daysJson: program.weekJson,
      isActive: true,
      loopEnabled: false,
    );
    await _repository.save(plan);
    activePlan = plan;
    plans = _repository.all();
    await _settings.setActivePlanUid(plan.uid);
    notifyListeners();
  }

  Future<void> startCustomPlan({
    required DateTime start,
    required DateTime end,
  }) async {
    final minutes = end.difference(start).inMinutes;
    final hours = (minutes / 60).ceil().clamp(1, 999).toInt();
    await _repository.deactivateAll();
    final plan = Plan(
      uid: 'flexi-${DateTime.now().millisecondsSinceEpoch}',
      name: 'Flexi',
      weeks: 1,
      startDate: start,
      daysJson: jsonEncode([
        ProgramDay(day: 1, fastHours: hours, startHour: start.hour).toJson(),
      ]),
      isActive: true,
      loopEnabled: false,
    );
    await _repository.save(plan);
    activePlan = plan;
    plans = _repository.all();
    await _settings.setActivePlanUid(plan.uid);
    notifyListeners();
  }

  String _daysJsonFor(int fastingHours, int eatHours) {
    return jsonEncode([
      ProgramDay(day: 1, fastHours: fastingHours, startHour: 20).toJson(),
    ]);
  }

  bool get isCycleEating => activePlan?.cyclePhase == 'eating';
  DateTime? get cycleNextAt => activePlan?.cycleNextAt;
  int get cycleEatHours => activePlan?.eatHours ?? 0;

  bool get activePlanLoops {
    final plan = activePlan;
    if (plan == null) return false;
    if (plan.loopEnabled != null) return plan.loopEnabled!;
    return templates.any(
      (template) =>
          template.name == plan.name && template.isLoopEnabled == true,
    );
  }

  Future<void> markFasting({
    required DateTime start,
    required int fastingHours,
  }) async {
    final plan = activePlan;
    if (plan == null) return;
    plan.loopEnabled = true;
    plan.cyclePhase = 'fasting';
    plan.cyclePhaseStartedAt = start;
    plan.cycleNextAt = start.add(Duration(hours: fastingHours));
    await _repository.save(plan);
    activePlan = plan;
    notifyListeners();
  }

  Future<void> markEating({
    required DateTime start,
    required int eatHours,
  }) async {
    final plan = activePlan;
    if (plan == null) return;
    plan.loopEnabled = true;
    plan.cyclePhase = 'eating';
    plan.cyclePhaseStartedAt = start;
    plan.cycleNextAt = start.add(Duration(hours: eatHours));
    await _repository.save(plan);
    activePlan = plan;
    notifyListeners();
  }

  /// Ends the current cycle but keeps the template's loop setting, so starting
  /// the same plan again loops without creating a duplicate plan.
  Future<void> stopCycle() async {
    final plan = activePlan;
    if (plan == null) return;
    plan.cyclePhase = null;
    plan.cyclePhaseStartedAt = null;
    plan.cycleNextAt = null;
    await _repository.save(plan);
    activePlan = plan;
    notifyListeners();
  }

  Future<void> addTemplate({
    required String name,
    required int fastingHours,
    required int eatHours,
    bool isLoopEnabled = false,
  }) async {
    final template = PlanTemplate(
      uid: 'template-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim().isEmpty ? '$fastingHours:$eatHours' : name.trim(),
      weeks: 1,
      fastingHours: fastingHours,
      eatHours: eatHours,
      isLoopEnabled: isLoopEnabled,
      daysJson: _daysJsonFor(fastingHours, eatHours),
      createdAt: DateTime.now(),
    );
    await _templateRepository.save(template);
    templates = _templateRepository.all();
    notifyListeners();
  }

  Future<void> updateTemplate(
    PlanTemplate template, {
    required String name,
    required int fastingHours,
    required int eatHours,
    bool isLoopEnabled = false,
  }) async {
    template.name = name.trim().isEmpty
        ? '$fastingHours:$eatHours'
        : name.trim();
    template.fastingHours = fastingHours;
    template.eatHours = eatHours;
    template.isLoopEnabled = isLoopEnabled;
    template.daysJson = _daysJsonFor(fastingHours, eatHours);
    await _templateRepository.save(template);
    templates = _templateRepository.all();
    notifyListeners();
  }

  Future<void> deleteTemplate(PlanTemplate template) async {
    await _templateRepository.delete(template);
    templates = _templateRepository.all();
    notifyListeners();
  }

  Future<void> startTemplate(PlanTemplate template) async {
    final fastingHours = template.fastingHours ?? 16;
    await _repository.deactivateAll();
    final plan = Plan(
      uid: '${template.uid}-${DateTime.now().millisecondsSinceEpoch}',
      name: template.name,
      weeks: 1,
      startDate: DateTime.now(),
      daysJson: template.daysJson.isEmpty
          ? _daysJsonFor(fastingHours, template.eatHours ?? 8)
          : template.daysJson,
      isActive: true,
      loopEnabled: template.isLoopEnabled ?? false,
      eatHours: template.eatHours ?? 8,
    );
    await _repository.save(plan);
    activePlan = plan;
    plans = _repository.all();
    await _settings.setActivePlanUid(plan.uid);
    notifyListeners();
  }

  Future<void> clearActivePlan() async {
    await _repository.deactivateAll();
    activePlan = null;
    plans = _repository.all();
    await _settings.setActivePlanUid(null);
    notifyListeners();
  }
}
