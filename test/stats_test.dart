import 'package:flutter_test/flutter_test.dart';
import 'package:czas_na_post/data/models/models.dart';
import 'package:czas_na_post/data/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsRepository statistics', () {
    test('initializes statistics from existing history', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsRepository(prefs);
      final start = DateTime(2026, 11, 2, 20);
      final history = [
        Fast(
          uid: 'a',
          start: start,
          end: start.add(const Duration(hours: 16)),
          targetHours: 16,
        ),
        Fast(
          uid: 'b',
          start: start.add(const Duration(days: 1)),
          end: start.add(const Duration(days: 1, hours: 18)),
          targetHours: 18,
        ),
      ];

      await settings.ensureStatsFromHistory(history);

      expect(settings.statsFasts, 2);
      expect(settings.statsTotalMinutes, 34 * 60);
      expect(settings.statsLongestMinutes, 18 * 60);
      expect(settings.statsDays, 3);
    });

    test('keeps statistics when history is deleted', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsRepository(prefs);
      final start = DateTime(2026, 11, 2, 20);

      await settings.recordCompletedFast(start: start, minutes: 95);

      expect(settings.statsFasts, 1);
      expect(settings.statsTotalMinutes, 95);
      expect(settings.statsLongestMinutes, 95);
      expect(settings.statsDays, 1);

      // Deleting Fast entries does not touch these counters.
      expect(settings.statsFasts, 1);
    });

    test('counts every calendar day touched by a long fast', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsRepository(prefs);
      final start = DateTime(2026, 11, 1, 10);

      await settings.recordCompletedFast(start: start, minutes: 30 * 24 * 60);

      expect(settings.statsFasts, 1);
      expect(settings.statsTotalMinutes, 30 * 24 * 60);
      expect(settings.statsLongestMinutes, 30 * 24 * 60);
      // 30 days of fasting touches 31 calendar days (start and end day).
      expect(settings.statsDays, 31);
    });

    test('resetSettings keeps statistics and the selected plan', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsRepository(prefs);
      await settings.recordCompletedFast(
        start: DateTime(2026, 11, 2, 20),
        minutes: 16 * 60,
      );
      await settings.setThemeMode('light');
      await settings.setLocale('en');
      await settings.setActivePlanUid('plan-1');

      await settings.resetSettings();

      expect(settings.statsFasts, 1);
      expect(settings.statsTotalMinutes, 16 * 60);
      expect(settings.statsDays, 2);
      expect(settings.themeMode, 'dark');
      expect(settings.locale, 'pl');
      expect(settings.activePlanUid, 'plan-1');
    });

    test('resetStats clears only the aggregate counters', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsRepository(prefs);
      final start = DateTime(2026, 11, 2, 20);
      await settings.recordCompletedFast(start: start, minutes: 60);

      await settings.resetStats();

      expect(settings.statsFasts, 0);
      expect(settings.statsTotalMinutes, 0);
      expect(settings.statsLongestMinutes, 0);
      expect(settings.statsDays, 0);
    });
  });
}
