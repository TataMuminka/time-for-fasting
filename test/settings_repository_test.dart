import 'package:czas_na_post/data/models/models.dart';
import 'package:czas_na_post/data/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _freshPrefs([
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsRepository', () {
    test('statistics accumulate completed fasts and their days', () async {
      final settings = SettingsRepository(await _freshPrefs());

      // 23:00 + 120 min spans two calendar days.
      await settings.recordCompletedFast(
        start: DateTime(2026, 3, 10, 23),
        minutes: 120,
      );

      expect(settings.statsFasts, 1);
      expect(settings.statsTotalMinutes, 120);
      expect(settings.statsLongestMinutes, 120);
      expect(settings.statsDays, 2);

      await settings.recordCompletedFast(
        start: DateTime(2026, 3, 12, 8),
        minutes: 60,
      );

      expect(settings.statsFasts, 2);
      expect(settings.statsTotalMinutes, 180);
      expect(settings.statsLongestMinutes, 120);
      expect(settings.statsDays, 3);
    });

    test('a fast over the autumn clock change counts every day', () async {
      // 22:00 + 40 h ends on 2026-10-26 at 13:00 in Europe/Warsaw, where the
      // 25th lasts 25 hours. Day arithmetic based on 24 h durations skipped the
      // last day; the test is meaningful when TZ has a DST change (see CI).
      final settings = SettingsRepository(await _freshPrefs());
      await settings.recordCompletedFast(
        start: DateTime(2026, 10, 24, 22),
        minutes: 40 * 60,
      );

      expect(settings.statsDays, 3);
    });

    test('ensureStatsFromHistory initialises once and never overwrites', () async {
      final settings = SettingsRepository(await _freshPrefs());
      final history = [
        Fast(
          uid: 'f1',
          start: DateTime(2026, 3, 1, 8),
          end: DateTime(2026, 3, 1, 20),
          targetHours: 12,
        ),
        Fast(
          uid: 'f2',
          start: DateTime(2026, 3, 2, 8),
          targetHours: 12,
        ),
      ];

      await settings.ensureStatsFromHistory(history);
      expect(settings.statsFasts, 1, reason: 'only completed fasts count');
      expect(settings.statsTotalMinutes, 12 * 60);

      await settings.recordCompletedFast(
        start: DateTime(2026, 3, 3, 8),
        minutes: 30,
      );
      await settings.ensureStatsFromHistory(history);

      expect(settings.statsFasts, 2);
      expect(settings.statsTotalMinutes, 12 * 60 + 30);
    });

    test('resetSettings keeps statistics and the active plan', () async {
      final settings = SettingsRepository(await _freshPrefs());
      await settings.setThemeMode('light');
      await settings.setLocale('en');
      await settings.setUnitSystem('us');
      await settings.recordCompletedFast(
        start: DateTime(2026, 3, 10, 8),
        minutes: 90,
      );
      await settings.setActivePlanUid('plan-1');

      await settings.resetSettings();

      expect(settings.themeMode, 'dark');
      expect(settings.locale, 'pl');
      expect(settings.unitSystem, 'europe');
      expect(settings.statsFasts, 1);
      expect(settings.statsTotalMinutes, 90);
      expect(settings.activePlanUid, 'plan-1');
    });

    test('snapshot and replaceAll restore every supported type', () async {
      final settings = SettingsRepository(await _freshPrefs());
      await settings.setThemeMode('light');
      await settings.setLocale('de');
      await settings.setUnitSystem('us');
      await settings.setNotificationsEnabled(false);
      await settings.setCurrentWeight(70.5);
      await settings.setHistorySectionOrder(['post', 'blood', 'weight']);
      final snapshot = settings.snapshot();

      final restored = SettingsRepository(await _freshPrefs());
      await restored.replaceAll(snapshot);

      expect(restored.themeMode, 'light');
      expect(restored.locale, 'de');
      expect(restored.unitSystem, 'us');
      expect(restored.notificationsEnabled, isFalse);
      expect(restored.currentWeight, 70.5);
      expect(restored.historySectionOrder, ['post', 'blood', 'weight']);
    });

    test('unitSystem falls back to the legacy units key', () async {
      final europe = SettingsRepository(await _freshPrefs());
      expect(europe.unitSystem, 'europe');

      final legacyPounds = SettingsRepository(
        await _freshPrefs({'units': 'lb'}),
      );
      expect(legacyPounds.unitSystem, 'us');
    });
  });
}
