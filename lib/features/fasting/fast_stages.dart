import 'package:flutter/material.dart';

/// One of the ten fasting stages. The boundaries are intentionally fixed and
/// match the content structure used by the project.
class FastStage {
  const FastStage({
    required this.index,
    required this.startHour,
    this.endHour,
    required this.titlePl,
    required this.titleEn,
    required this.shortPl,
    required this.shortEn,
    required this.icon,
    required this.color,
  });

  final int index;
  final int startHour;
  final int? endHour;
  final String titlePl;
  final String titleEn;
  final String shortPl;
  final String shortEn;
  final IconData icon;
  final Color color;

  String title(String languageCode) => languageCode == 'pl' ? titlePl : titleEn;

  String short(String languageCode) => languageCode == 'pl' ? shortPl : shortEn;

  String rangeLabel() {
    if (endHour == null) return '${startHour}h+';
    return '$startHour–${endHour}h';
  }
}

class FastStages {
  FastStages._();

  static const List<FastStage> all = [
    FastStage(
      index: 0,
      startHour: 0,
      endHour: 2,
      titlePl: 'Trawienie',
      titleEn: 'Digestion',
      shortPl: 'Organizm trawi ostatni posiłek.',
      shortEn: 'Your body is digesting the last meal.',
      icon: Icons.restaurant_outlined,
      color: Color(0xFF6B8AFD),
    ),
    FastStage(
      index: 1,
      startHour: 2,
      endHour: 5,
      titlePl: 'Spadek cukru',
      titleEn: 'Blood sugar dip',
      shortPl: 'Poziom glukozy zaczyna spadać.',
      shortEn: 'Glucose levels begin to fall.',
      icon: Icons.trending_down,
      color: Color(0xFF4C9AFF),
    ),
    FastStage(
      index: 2,
      startHour: 5,
      endHour: 8,
      titlePl: 'Równowaga',
      titleEn: 'Balance',
      shortPl: 'Organizm stabilizuje poziom energii.',
      shortEn: 'Your body stabilises energy levels.',
      icon: Icons.balance,
      color: Color(0xFF36C5D0),
    ),
    FastStage(
      index: 3,
      startHour: 8,
      endHour: 12,
      titlePl: 'Zmiana źródła energii',
      titleEn: 'Fuel switch',
      shortPl: 'Zaczyna się glukoneogeneza.',
      shortEn: 'Gluconeogenesis begins.',
      icon: Icons.swap_horiz,
      color: Color(0xFF2DBE8A),
    ),
    FastStage(
      index: 4,
      startHour: 12,
      endHour: 18,
      titlePl: 'Spalanie tłuszczu',
      titleEn: 'Fat burning',
      shortPl: 'Tłuszcz staje się głównym paliwem.',
      shortEn: 'Fat becomes the main fuel source.',
      icon: Icons.local_fire_department_outlined,
      color: Color(0xFF6BCB4B),
    ),
    FastStage(
      index: 5,
      startHour: 18,
      endHour: 24,
      titlePl: 'Ketoza',
      titleEn: 'Ketosis',
      shortPl: 'Ketony wspierają pracę mózgu.',
      shortEn: 'Ketones support brain function.',
      icon: Icons.bolt_outlined,
      color: Color(0xFFC9D64A),
    ),
    FastStage(
      index: 6,
      startHour: 24,
      endHour: 48,
      titlePl: 'Autofagia',
      titleEn: 'Autophagy',
      shortPl: 'Komórki uruchamiają procesy naprawcze.',
      shortEn: 'Cells start repair processes.',
      icon: Icons.autorenew,
      color: Color(0xFFFFC44D),
    ),
    FastStage(
      index: 7,
      startHour: 48,
      endHour: 54,
      titlePl: 'Hormon wzrostu',
      titleEn: 'Growth hormone',
      shortPl: 'Wzrost hormonu wzrostu i ochrona mięśni.',
      shortEn: 'Growth hormone rises and protects muscle.',
      icon: Icons.fitness_center,
      color: Color(0xFFFF9F43),
    ),
    FastStage(
      index: 8,
      startHour: 54,
      endHour: 72,
      titlePl: 'Wrażliwość na insulinę',
      titleEn: 'Insulin sensitivity',
      shortPl: 'Poprawia się kontrola poziomu glukozy.',
      shortEn: 'Glucose control improves.',
      icon: Icons.shield_outlined,
      color: Color(0xFFFF7043),
    ),
    FastStage(
      index: 9,
      startHour: 72,
      titlePl: 'Odnowa odporności',
      titleEn: 'Immune renewal',
      shortPl: 'Najgłębszy etap — wymaga ostrożności.',
      shortEn: 'The deepest stage — handle with care.',
      icon: Icons.verified_outlined,
      color: Color(0xFFB06AB3),
    ),
  ];

  static FastStage forElapsed(Duration elapsed) {
    final hours = elapsed.inMinutes / 60.0;
    for (var i = all.length - 1; i >= 0; i--) {
      if (hours >= all[i].startHour) return all[i];
    }
    return all.first;
  }

  static FastStage? next(FastStage stage) {
    final nextIndex = stage.index + 1;
    if (nextIndex >= all.length) return null;
    return all[nextIndex];
  }

  static String formatCountdown(Duration duration) {
    if (duration.inDays > 0) {
      final hours = duration.inHours % 24;
      return '${duration.inDays} d ${hours.toString().padLeft(2, '0')} h';
    }
    return formatClock(duration);
  }

  static String formatClock(Duration duration) {
    final totalSeconds = duration.inSeconds.abs();
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  static String formatShort(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours == 0) return '${minutes}m';
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  /// A longer, journal-style duration label, e.g. "4 d 4 godz. 0 min".
  static String formatLong(Duration duration, String languageCode) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    if (languageCode == 'pl') {
      if (days > 0) return '$days d $hours godz. $minutes min';
      if (hours > 0) return '$hours godz. $minutes min';
      return '$minutes min';
    }
    if (languageCode == 'hi') {
      if (days > 0) return '$days दिन $hours घं $minutes मिन';
      if (hours > 0) return '$hours घं $minutes मिन';
      return '$minutes मिन';
    }
    if (languageCode == 'de') {
      if (days > 0) return '$days T $hours Std. $minutes Min.';
      if (hours > 0) return '$hours Std. $minutes Min.';
      return '$minutes Min.';
    }
    if (days > 0) return '$days d $hours h $minutes min';
    if (hours > 0) return '$hours h $minutes min';
    return '$minutes min';
  }
}
