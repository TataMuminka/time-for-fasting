import 'dart:convert';

import 'package:flutter/material.dart';

import '../onboarding/onboarding_models.dart';

class ProgramDay {
  const ProgramDay({
    required this.day,
    required this.fastHours,
    required this.startHour,
    this.isRestDay = false,
  });

  final int day;
  final int fastHours;
  final int startHour;
  final bool isRestDay;

  Map<String, dynamic> toJson() => {
    'day': day,
    'fastHours': fastHours,
    'startHour': startHour,
    'isRestDay': isRestDay,
  };

  factory ProgramDay.fromJson(Map<String, dynamic> json) => ProgramDay(
    day: json['day'] as int? ?? 1,
    fastHours: json['fastHours'] as int? ?? 16,
    startHour: json['startHour'] as int? ?? 20,
    isRestDay: json['isRestDay'] as bool? ?? false,
  );
}

/// A quick fasting preset. There are no multi-day programs anymore.
class Program {
  const Program({
    required this.id,
    required this.name,
    required this.fastingHours,
    required this.eatHours,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
    this.isLong = false,
    this.isFlexi = false,
  });

  final String id;
  final String name;
  final int fastingHours;
  final int eatHours;
  final String description;
  final String category;
  final IconData icon;
  final Color color;
  final bool isLong;
  final bool isFlexi;

  /// Kept for compatibility with old call sites; a quick preset lasts one day.
  int get durationDays => 1;

  /// Kept for compatibility with old call sites.
  String get level => category;

  List<ProgramDay> get week {
    if (isLong) {
      return List.generate(7, (index) {
        return ProgramDay(
          day: index + 1,
          fastHours: index == 0 ? fastingHours : 0,
          startHour: 20,
          isRestDay: index != 0,
        );
      });
    }
    return List.generate(7, (index) {
      return ProgramDay(day: index + 1, fastHours: fastingHours, startHour: 20);
    });
  }

  String get weekJson => jsonEncode(week.map((day) => day.toJson()).toList());
}

class Programs {
  Programs._();

  static const all = <Program>[
    Program(
      id: 'flexi',
      name: 'Flexi',
      fastingHours: 16,
      eatHours: 8,
      description: 'Elastyczny — wybierz dokładny start i koniec postu.',
      category: 'Flexi',
      icon: Icons.tune,
      color: Color(0xFF36C5D0),
      isFlexi: true,
    ),

    // Krótkie
    Program(
      id: '11-13',
      name: '11:13',
      fastingHours: 11,
      eatHours: 13,
      description: 'Bardzo łagodne okno postu na start.',
      category: 'Krótkie',
      icon: Icons.timelapse,
      color: Color(0xFF4C9AFF),
    ),
    Program(
      id: '12-12',
      name: '12:12',
      fastingHours: 12,
      eatHours: 12,
      description: 'Równowaga między postem a jedzeniem.',
      category: 'Krótkie',
      icon: Icons.timelapse,
      color: Color(0xFF4C9AFF),
    ),
    Program(
      id: '13-11',
      name: '13:11',
      fastingHours: 13,
      eatHours: 11,
      description: 'Lekkie wydłużenie postu bez presji.',
      category: 'Krótkie',
      icon: Icons.timelapse,
      color: Color(0xFF4C9AFF),
    ),
    Program(
      id: '14-10',
      name: '14:10',
      fastingHours: 14,
      eatHours: 10,
      description: 'Spokojny rytm dla początkujących.',
      category: 'Krótkie',
      icon: Icons.timelapse,
      color: Color(0xFF4C9AFF),
    ),
    Program(
      id: '15-9',
      name: '15:9',
      fastingHours: 15,
      eatHours: 9,
      description: 'Kolejny krok w stronę 16:8.',
      category: 'Krótkie',
      icon: Icons.timelapse,
      color: Color(0xFF4C9AFF),
    ),

    // Średnie
    Program(
      id: '16-8',
      name: '16:8',
      fastingHours: 16,
      eatHours: 8,
      description: 'Najpopularniejsze okno postu.',
      category: 'Średnie',
      icon: Icons.bolt_outlined,
      color: Color(0xFF2DBE8A),
    ),
    Program(
      id: '17-7',
      name: '17:7',
      fastingHours: 17,
      eatHours: 7,
      description: 'Nieco dłuższy post, wciąż elastyczny.',
      category: 'Średnie',
      icon: Icons.bolt_outlined,
      color: Color(0xFF2DBE8A),
    ),
    Program(
      id: '18-6',
      name: '18:6',
      fastingHours: 18,
      eatHours: 6,
      description: 'Dłuższe okno regeneracji i spalania.',
      category: 'Średnie',
      icon: Icons.bolt_outlined,
      color: Color(0xFF2DBE8A),
    ),
    Program(
      id: '19-5',
      name: '19:5',
      fastingHours: 19,
      eatHours: 5,
      description: 'Krótkie okno jedzenia dla wprawionych.',
      category: 'Średnie',
      icon: Icons.bolt_outlined,
      color: Color(0xFF2DBE8A),
    ),

    // Zaawansowane
    Program(
      id: '20-4',
      name: '20:4',
      fastingHours: 20,
      eatHours: 4,
      description: 'Zaawansowane okno postu.',
      category: 'Zaawansowane',
      icon: Icons.local_fire_department_outlined,
      color: Color(0xFFFFB74D),
    ),
    Program(
      id: '21-3',
      name: '21:3',
      fastingHours: 21,
      eatHours: 3,
      description: 'Dla osób z dużym doświadczeniem.',
      category: 'Zaawansowane',
      icon: Icons.local_fire_department_outlined,
      color: Color(0xFFFFB74D),
    ),
    Program(
      id: '22-2',
      name: '22:2',
      fastingHours: 22,
      eatHours: 2,
      description: 'Bardzo krótkie okno jedzenia.',
      category: 'Zaawansowane',
      icon: Icons.local_fire_department_outlined,
      color: Color(0xFFFFB74D),
    ),
    Program(
      id: '23-1',
      name: '23:1',
      fastingHours: 23,
      eatHours: 1,
      description: 'Ekstremalne okno jedzenia — tylko dla doświadczonych.',
      category: 'Zaawansowane',
      icon: Icons.local_fire_department_outlined,
      color: Color(0xFFFFB74D),
    ),

    // Długie posty
    Program(
      id: 'long-24',
      name: '24h',
      fastingHours: 24,
      eatHours: 0,
      description: 'Pełna doba postu.',
      category: 'Długie',
      icon: Icons.auto_awesome_outlined,
      color: Color(0xFFFF7043),
      isLong: true,
    ),
    Program(
      id: 'long-36',
      name: '36h',
      fastingHours: 36,
      eatHours: 0,
      description: 'Post 36-godzinny.',
      category: 'Długie',
      icon: Icons.auto_awesome_outlined,
      color: Color(0xFFFF7043),
      isLong: true,
    ),
    Program(
      id: 'long-42',
      name: '42h',
      fastingHours: 42,
      eatHours: 0,
      description: 'Post 42-godzinny.',
      category: 'Długie',
      icon: Icons.auto_awesome_outlined,
      color: Color(0xFFFF7043),
      isLong: true,
    ),
    Program(
      id: 'long-48',
      name: '48h',
      fastingHours: 48,
      eatHours: 0,
      description: 'Post 48-godzinny.',
      category: 'Długie',
      icon: Icons.auto_awesome_outlined,
      color: Color(0xFFFF7043),
      isLong: true,
    ),
    Program(
      id: 'long-72',
      name: '72h',
      fastingHours: 72,
      eatHours: 0,
      description: 'Najdłuższy wariant — tylko dla doświadczonych.',
      category: 'Długie',
      icon: Icons.auto_awesome_outlined,
      color: Color(0xFFFF7043),
      isLong: true,
    ),
  ];

  static Program recommend(FastingGoal goal, FastingExperience experience) {
    switch (goal) {
      case FastingGoal.weightLoss:
        return all.firstWhere(
          (p) =>
              p.name ==
              (experience == FastingExperience.advanced ? '18:6' : '14:10'),
        );
      case FastingGoal.metabolic:
        return all.firstWhere((p) => p.name == '16:8');
      case FastingGoal.mental:
        return all.firstWhere((p) => p.name == '17:7');
      case FastingGoal.energy:
        return all.firstWhere((p) => p.name == '15:9');
      case FastingGoal.explore:
        return all.firstWhere(
          (p) =>
              p.name ==
              (experience == FastingExperience.beginner ? '12:12' : '16:8'),
        );
    }
  }

  static Program byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => all.first);
}
