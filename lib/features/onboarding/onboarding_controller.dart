import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/settings_repository.dart';
import '../plans/programs.dart';
import 'onboarding_models.dart';

class OnboardingController extends ChangeNotifier {
  OnboardingController(this._settings);

  final SettingsRepository _settings;

  FastingGoal goal = FastingGoal.weightLoss;
  bool goalSelected = false;
  FastingExperience experience = FastingExperience.beginner;
  CommitmentTimeline timeline = CommitmentTimeline.threeMonths;
  double? currentWeight;
  double? targetWeight;

  Program get recommendedProgram => Programs.recommend(goal, experience);

  Future<void> load() async {
    goal = _goalFromKey(_settings.goal) ?? goal;
    goalSelected = _settings.goal != null;
    experience = _experienceFromKey(_settings.experience) ?? experience;
    timeline = _timelineFromKey(_settings.timeline) ?? timeline;
    currentWeight = _settings.currentWeight;
    targetWeight = _settings.targetWeight;
    notifyListeners();
  }

  void setGoal(FastingGoal value) {
    goal = value;
    goalSelected = true;
    notifyListeners();
  }

  void setExperience(FastingExperience value) {
    experience = value;
    notifyListeners();
  }

  void setTimeline(CommitmentTimeline value) {
    timeline = value;
    notifyListeners();
  }

  void setWeights({double? current, double? target}) {
    currentWeight = current;
    targetWeight = target;
    notifyListeners();
  }

  Future<void> save() async {
    await _settings.setGoal(goal.name);
    await _settings.setExperience(experience.name);
    await _settings.setTimeline(timeline.name);
    if (currentWeight != null) await _settings.setCurrentWeight(currentWeight!);
    if (targetWeight != null) await _settings.setTargetWeight(targetWeight!);
  }

  void reset() {
    goal = FastingGoal.weightLoss;
    goalSelected = false;
    experience = FastingExperience.beginner;
    timeline = CommitmentTimeline.threeMonths;
    currentWeight = null;
    targetWeight = null;
    notifyListeners();
  }

  FastingGoal? _goalFromKey(String? key) {
    if (key == null) return null;
    return FastingGoal.values.where((value) => value.name == key).firstOrNull;
  }

  FastingExperience? _experienceFromKey(String? key) {
    if (key == null) return null;
    return FastingExperience.values
        .where((value) => value.name == key)
        .firstOrNull;
  }

  CommitmentTimeline? _timelineFromKey(String? key) {
    if (key == null) return null;
    return CommitmentTimeline.values
        .where((value) => value.name == key)
        .firstOrNull;
  }

  String newUid() => const Uuid().v4();
}
