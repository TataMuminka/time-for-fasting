import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Preferences-backed settings and statistics.
///
/// Statistics are kept here (not in the database) so that wiping history does
/// not reset them; only Settings -> Data does, explicitly.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const onboardingCompleteKey = 'onboarding_complete';
  static const userNameKey = 'user_name';
  static const themeModeKey = 'theme_mode';
  static const accentColorKey = 'accent_color';
  static const appThemeKey = 'app_theme';
  static const localeKey = 'locale';
  static const goalKey = 'goal';
  static const experienceKey = 'experience';
  static const timelineKey = 'timeline';
  static const currentWeightKey = 'current_weight';
  static const targetWeightKey = 'target_weight';
  static const unitsKey = 'units';
  static const unitSystemKey = 'unit_system';
  static const hideOtherPlansKey = 'hide_other_plans';
  static const notificationsKey = 'notifications_enabled';
  static const persistentNotificationKey = 'persistent_notification';
  static const soundFastEndKey = 'sound_fast_end';
  static const soundCycleStartKey = 'sound_cycle_start';
  static const materialYouEnabledKey = 'material_you_enabled';
  static const ringAccentKey = 'ring_accent';
  static const historySectionOrderKey = 'history_section_order';
  static const trackingSectionOrderKey = 'tracking_section_order';
  static const statsFastsKey = 'stats_fasts';
  static const statsTotalMinutesKey = 'stats_total_minutes';
  static const statsLongestMinutesKey = 'stats_longest_minutes';
  static const statsDaysKey = 'stats_days';
  static const statsInitializedKey = 'stats_initialized';
  static const activePlanUidKey = 'active_plan_uid';

  bool get onboardingComplete => _prefs.getBool(onboardingCompleteKey) ?? false;
  Future<void> setOnboardingComplete(bool value) =>
      _prefs.setBool(onboardingCompleteKey, value);

  String get userName => _prefs.getString(userNameKey) ?? '';
  Future<void> setUserName(String value) =>
      _prefs.setString(userNameKey, value);

  String get themeMode => _prefs.getString(themeModeKey) ?? 'dark';
  Future<void> setThemeMode(String value) =>
      _prefs.setString(themeModeKey, value);

  String get accentColor => _prefs.getString(accentColorKey) ?? 'blue';
  Future<void> setAccentColor(String value) =>
      _prefs.setString(accentColorKey, value);

  String get appTheme => _prefs.getString(appThemeKey) ?? '';
  Future<void> setAppTheme(String value) =>
      _prefs.setString(appThemeKey, value);

  /// Saved language, or null when the user never chose one.
  String? get localeOrNull => _prefs.getString(localeKey);

  String get locale => localeOrNull ?? 'pl';
  Future<void> setLocale(String value) => _prefs.setString(localeKey, value);

  String? get goal => _prefs.getString(goalKey);
  Future<void> setGoal(String value) => _prefs.setString(goalKey, value);

  String? get experience => _prefs.getString(experienceKey);
  Future<void> setExperience(String value) =>
      _prefs.setString(experienceKey, value);

  String? get timeline => _prefs.getString(timelineKey);
  Future<void> setTimeline(String value) =>
      _prefs.setString(timelineKey, value);

  double? get currentWeight => _prefs.getDouble(currentWeightKey);
  Future<void> setCurrentWeight(double value) =>
      _prefs.setDouble(currentWeightKey, value);

  double? get targetWeight => _prefs.getDouble(targetWeightKey);
  Future<void> setTargetWeight(double value) =>
      _prefs.setDouble(targetWeightKey, value);

  String get unitSystem {
    final stored = _prefs.getString(unitSystemKey);
    if (stored != null) return stored;
    return (_prefs.getString(unitsKey) ?? 'kg') == 'lb' ? 'us' : 'europe';
  }

  Future<void> setUnitSystem(String value) =>
      _prefs.setString(unitSystemKey, value);

  bool get hideOtherPlans => _prefs.getBool(hideOtherPlansKey) ?? false;
  Future<void> setHideOtherPlans(bool value) =>
      _prefs.setBool(hideOtherPlansKey, value);

  bool get notificationsEnabled => _prefs.getBool(notificationsKey) ?? true;
  Future<void> setNotificationsEnabled(bool value) =>
      _prefs.setBool(notificationsKey, value);

  bool get persistentNotification =>
      _prefs.getBool(persistentNotificationKey) ?? true;
  Future<void> setPersistentNotification(bool value) =>
      _prefs.setBool(persistentNotificationKey, value);

  bool get soundFastEnd => _prefs.getBool(soundFastEndKey) ?? true;
  Future<void> setSoundFastEnd(bool value) =>
      _prefs.setBool(soundFastEndKey, value);

  bool get soundCycleStart => _prefs.getBool(soundCycleStartKey) ?? true;
  Future<void> setSoundCycleStart(bool value) =>
      _prefs.setBool(soundCycleStartKey, value);

  bool get materialYouEnabled => _prefs.getBool(materialYouEnabledKey) ?? false;
  Future<void> setMaterialYouEnabled(bool value) =>
      _prefs.setBool(materialYouEnabledKey, value);

  String get ringAccent => _prefs.getString(ringAccentKey) ?? 'amber';
  Future<void> setRingAccent(String value) =>
      _prefs.setString(ringAccentKey, value);

  List<String>? get historySectionOrder =>
      _prefs.getStringList(historySectionOrderKey);
  Future<void> setHistorySectionOrder(List<String> value) =>
      _prefs.setStringList(historySectionOrderKey, value);

  List<String>? get trackingSectionOrder =>
      _prefs.getStringList(trackingSectionOrderKey);
  Future<void> setTrackingSectionOrder(List<String> value) =>
      _prefs.setStringList(trackingSectionOrderKey, value);

  int get statsFasts => _prefs.getInt(statsFastsKey) ?? 0;
  int get statsTotalMinutes => _prefs.getInt(statsTotalMinutesKey) ?? 0;
  int get statsLongestMinutes => _prefs.getInt(statsLongestMinutesKey) ?? 0;
  int get statsDays => (_prefs.getStringList(statsDaysKey) ?? const []).length;

  String _statsDayKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> ensureStatsFromHistory(List<Fast> history) async {
    if (_prefs.getBool(statsInitializedKey) == true) return;
    final days = <String>{};
    var totalMinutes = 0;
    var longestMinutes = 0;
    for (final fast in history.where((entry) => entry.end != null)) {
      final minutes = fast.duration.inMinutes;
      totalMinutes += minutes;
      if (minutes > longestMinutes) longestMinutes = minutes;
      days.addAll(_statsDaysForFast(start: fast.start, minutes: minutes));
    }
    await _prefs.setInt(
      statsFastsKey,
      history.where((e) => e.end != null).length,
    );
    await _prefs.setInt(statsTotalMinutesKey, totalMinutes);
    await _prefs.setInt(statsLongestMinutesKey, longestMinutes);
    await _prefs.setStringList(statsDaysKey, days.toList());
    await _prefs.setBool(statsInitializedKey, true);
  }

  Set<String> _statsDaysForFast({
    required DateTime start,
    required int minutes,
  }) {
    final days = <String>{};
    final safeMinutes = minutes < 0 ? 0 : minutes;
    final end = start.add(Duration(minutes: safeMinutes));
    // A fast that ends exactly at midnight does not fast on the next day.
    final last = safeMinutes == 0
        ? start
        : end.subtract(const Duration(seconds: 1));
    var cursor = DateTime(start.year, start.month, start.day);
    final lastDay = DateTime(last.year, last.month, last.day);
    while (!cursor.isAfter(lastDay)) {
      days.add(_statsDayKey(cursor));
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return days;
  }

  Future<void> recordCompletedFast({
    required DateTime start,
    required int minutes,
  }) async {
    final safeMinutes = minutes < 0 ? 0 : minutes;
    await _prefs.setInt(statsFastsKey, statsFasts + 1);
    await _prefs.setInt(statsTotalMinutesKey, statsTotalMinutes + safeMinutes);
    if (safeMinutes > statsLongestMinutes) {
      await _prefs.setInt(statsLongestMinutesKey, safeMinutes);
    }
    final days = (_prefs.getStringList(statsDaysKey) ?? <String>[]).toSet();
    days.addAll(_statsDaysForFast(start: start, minutes: safeMinutes));
    await _prefs.setStringList(statsDaysKey, days.toList());
    await _prefs.setBool(statsInitializedKey, true);
  }

  Future<void> resetStats() async {
    await _prefs.setInt(statsFastsKey, 0);
    await _prefs.setInt(statsTotalMinutesKey, 0);
    await _prefs.setInt(statsLongestMinutesKey, 0);
    await _prefs.setStringList(statsDaysKey, const []);
    await _prefs.setBool(statsInitializedKey, true);
  }

  String? get activePlanUid => _prefs.getString(activePlanUidKey);
  Future<void> setActivePlanUid(String? value) async {
    if (value == null) {
      await _prefs.remove(activePlanUidKey);
    } else {
      await _prefs.setString(activePlanUidKey, value);
    }
  }

  Map<String, Object?> snapshot() => {
    for (final key in _prefs.getKeys()) key: _prefs.get(key),
  };

  Future<void> replaceAll(Map<String, Object?> values) async {
    await _prefs.clear();
    for (final entry in values.entries) {
      final value = entry.value;
      if (value is bool) {
        await _prefs.setBool(entry.key, value);
      } else if (value is int) {
        await _prefs.setInt(entry.key, value);
      } else if (value is double) {
        await _prefs.setDouble(entry.key, value);
      } else if (value is String) {
        await _prefs.setString(entry.key, value);
      } else if (value is List) {
        await _prefs.setStringList(
          entry.key,
          value.whereType<String>().toList(),
        );
      }
    }
  }

  /// Clears preferences but keeps the statistics and the selected plan.
  Future<void> resetSettings() async {
    final stats = <String, Object?>{
      statsFastsKey: _prefs.getInt(statsFastsKey),
      statsTotalMinutesKey: _prefs.getInt(statsTotalMinutesKey),
      statsLongestMinutesKey: _prefs.getInt(statsLongestMinutesKey),
      statsDaysKey: _prefs.getStringList(statsDaysKey),
      statsInitializedKey: _prefs.getBool(statsInitializedKey),
      activePlanUidKey: _prefs.getString(activePlanUidKey),
    };
    await _prefs.clear();
    for (final entry in stats.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (value is bool) {
        await _prefs.setBool(entry.key, value);
      } else if (value is int) {
        await _prefs.setInt(entry.key, value);
      } else if (value is String) {
        await _prefs.setString(entry.key, value);
      } else if (value is List) {
        await _prefs.setStringList(
          entry.key,
          value.whereType<String>().toList(),
        );
      }
    }
  }

  Future<void> reset() async {
    await _prefs.clear();
  }
}
