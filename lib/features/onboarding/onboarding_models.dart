import 'package:flutter/material.dart';

enum FastingGoal { weightLoss, metabolic, mental, energy, explore }

enum FastingExperience { beginner, intermediate, advanced }

enum CommitmentTimeline { oneMonth, threeMonths, sixMonths, noDeadline }

extension FastingGoalX on FastingGoal {
  String get labelKey => switch (this) {
    FastingGoal.weightLoss => 'goal_weight_loss',
    FastingGoal.metabolic => 'goal_metabolic',
    FastingGoal.mental => 'goal_mental',
    FastingGoal.energy => 'goal_energy',
    FastingGoal.explore => 'goal_explore',
  };

  String get subtitleKey => switch (this) {
    FastingGoal.weightLoss => 'goal_weight_loss_sub',
    FastingGoal.metabolic => 'goal_metabolic_sub',
    FastingGoal.mental => 'goal_mental_sub',
    FastingGoal.energy => 'goal_energy_sub',
    FastingGoal.explore => 'goal_explore_sub',
  };

  IconData get icon => switch (this) {
    FastingGoal.weightLoss => Icons.monitor_weight_outlined,
    FastingGoal.metabolic => Icons.eco_outlined,
    FastingGoal.mental => Icons.psychology_outlined,
    FastingGoal.energy => Icons.bolt_outlined,
    FastingGoal.explore => Icons.explore_outlined,
  };
}

extension FastingExperienceX on FastingExperience {
  String get labelKey => switch (this) {
    FastingExperience.beginner => 'experience_beginner',
    FastingExperience.intermediate => 'experience_intermediate',
    FastingExperience.advanced => 'experience_advanced',
  };

  String get subtitleKey => switch (this) {
    FastingExperience.beginner => 'experience_beginner_sub',
    FastingExperience.intermediate => 'experience_intermediate_sub',
    FastingExperience.advanced => 'experience_advanced_sub',
  };
}

extension CommitmentTimelineX on CommitmentTimeline {
  String get labelKey => switch (this) {
    CommitmentTimeline.oneMonth => 'timeline_one_month',
    CommitmentTimeline.threeMonths => 'timeline_three_months',
    CommitmentTimeline.sixMonths => 'timeline_six_months',
    CommitmentTimeline.noDeadline => 'timeline_no_deadline',
  };
}
