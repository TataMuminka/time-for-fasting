import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import '../../data/repositories/settings_repository.dart';
import '../../data/services/native_bridge.dart';
import '../../shared/units.dart';
import '../locale_resolution.dart';
import '../theme.dart';

const historySections = <String>['posts', 'blood', 'weight', 'notes'];
const trackingSections = <String>['posts', 'blood', 'weight', 'more'];

/// Keeps saved section ids only when they are known, removes duplicates and
/// appends any newly introduced sections at the end.
List<String> sanitizeSectionOrder(
  Iterable<String>? stored,
  List<String> defaults,
) {
  final result = <String>[];
  for (final id in stored ?? const <String>[]) {
    if (defaults.contains(id) && !result.contains(id)) result.add(id);
  }
  for (final id in defaults) {
    if (!result.contains(id)) result.add(id);
  }
  return result;
}

class AppController extends ChangeNotifier with WidgetsBindingObserver {
  AppController(this._settings, this._native);

  final SettingsRepository _settings;
  final NativeBridge _native;

  ThemeMode themeMode = ThemeMode.dark;
  String themeKey = AppThemes.lucentOrng.key;
  String ringAccentKey = AppAccents.amber.key;
  Locale locale = const Locale('en');
  bool onboardingComplete = false;
  String userName = '';
  UnitSystem unitSystem = UnitSystem.europe;
  bool hideOtherPlans = false;
  bool notificationsEnabled = true;
  bool persistentNotification = true;
  bool soundFastEnd = true;
  bool soundCycleStart = true;
  bool materialYouSupported = false;
  bool materialYouEnabled = false;
  MaterialYouColors? materialYouColors;
  List<String> historySectionOrder = [...historySections];
  List<String> trackingSectionOrder = [...trackingSections];

  AppThemeOption get themeOption => AppThemes.byKey(themeKey);
  AppAccent get ringAccent => AppAccents.byKey(ringAccentKey);

  Future<void> init() async {
    WidgetsBinding.instance.addObserver(this);
    themeMode = switch (_settings.themeMode) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    final storedTheme = _settings.appTheme;
    themeKey = AppThemes.all.any((option) => option.key == storedTheme)
        ? storedTheme
        : AppThemes.legacyAccentKey(_settings.accentColor);
    final languageCode = resolveInitialLocale(
      stored: _settings.localeOrNull,
      system: PlatformDispatcher.instance.locale.languageCode,
    );
    // The resolved language is not stored: without an explicit choice the app
    // keeps following the system language on every launch.
    locale = Locale(languageCode);
    await _syncNativeLocale();
    onboardingComplete = _settings.onboardingComplete;
    userName = _settings.userName;
    unitSystem = UnitSystemInfo.fromKey(_settings.unitSystem);
    hideOtherPlans = _settings.hideOtherPlans;
    notificationsEnabled = _settings.notificationsEnabled;
    persistentNotification = _settings.persistentNotification;
    soundFastEnd = _settings.soundFastEnd;
    soundCycleStart = _settings.soundCycleStart;
    materialYouColors = await _readMaterialYouColors();
    materialYouSupported = materialYouColors != null;
    materialYouEnabled = materialYouSupported && _settings.materialYouEnabled;
    ringAccentKey = AppAccents.byKey(_settings.ringAccent).key;
    historySectionOrder = sanitizeSectionOrder(
      _settings.historySectionOrder,
      historySections,
    );
    trackingSectionOrder = sanitizeSectionOrder(
      _settings.trackingSectionOrder,
      trackingSections,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _settings.setThemeMode(switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
    notifyListeners();
  }

  Future<void> setAppTheme(String key) async {
    themeKey = AppThemes.byKey(key).key;
    await _settings.setAppTheme(themeKey);
    notifyListeners();
  }

  Future<void> setRingAccent(String key) async {
    ringAccentKey = AppAccents.byKey(key).key;
    await _settings.setRingAccent(ringAccentKey);
    notifyListeners();
  }

  Future<void> setLocale(Locale value) async {
    locale = value;
    await _settings.setLocale(value.languageCode);
    await _syncNativeLocale();
    notifyListeners();
  }

  Future<void> _syncNativeLocale() async {
    final names = _channelNames[locale.languageCode] ?? _channelNames['pl']!;
    await _native.setAppLocale(
      locale.languageCode,
      statusName: names.status,
      statusDescription: names.statusDescription,
      alertsName: names.alerts,
      alertsDescription: names.alertsDescription,
    );
  }

  /// Accent used by the native notification. Material You follows the
  /// wallpaper primary; otherwise the selected ring accent is used.
  int get notificationAccentColor {
    if (materialYouEnabled) {
      final colors = materialYouColors;
      if (colors != null) {
        final brightness = switch (themeMode) {
          ThemeMode.light => Brightness.light,
          ThemeMode.dark => Brightness.dark,
          ThemeMode.system =>
            WidgetsBinding.instance.platformDispatcher.platformBrightness,
        };
        return colors.schemeFor(brightness).primary.toARGB32();
      }
    }
    return ringAccent.color.toARGB32();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && materialYouEnabled) {
      unawaited(refreshMaterialYou());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> setUserName(String value) async {
    userName = value.trim();
    await _settings.setUserName(userName);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboardingComplete = true;
    await _settings.setOnboardingComplete(true);
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    onboardingComplete = false;
    await _settings.setOnboardingComplete(false);
    notifyListeners();
  }

  MeasurementUnits get measurementUnits => MeasurementUnits(unitSystem);

  Future<void> setUnitSystem(UnitSystem value) async {
    unitSystem = value;
    await _settings.setUnitSystem(value.name);
    notifyListeners();
  }

  Future<void> setHideOtherPlans(bool value) async {
    hideOtherPlans = value;
    await _settings.setHideOtherPlans(value);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled = value;
    await _settings.setNotificationsEnabled(value);
    notifyListeners();
  }

  Future<void> reloadSettings() async {
    await init();
    notifyListeners();
  }

  Future<void> setPersistentNotification(bool value) async {
    persistentNotification = value;
    await _settings.setPersistentNotification(value);
    notifyListeners();
  }

  Future<void> setSoundFastEnd(bool value) async {
    soundFastEnd = value;
    await _settings.setSoundFastEnd(value);
    notifyListeners();
  }

  Future<void> setSoundCycleStart(bool value) async {
    soundCycleStart = value;
    await _settings.setSoundCycleStart(value);
    notifyListeners();
  }

  Future<MaterialYouColors?> _readMaterialYouColors() async {
    try {
      final palette = await _native.materialYouColors();
      if (palette == null) return null;
      return MaterialYouColors(palette);
    } catch (_) {
      return null;
    }
  }

  Future<void> setMaterialYouEnabled(bool value) async {
    if (value && !materialYouSupported) return;
    if (value) {
      final colors = await _readMaterialYouColors();
      if (colors == null) {
        materialYouSupported = false;
        materialYouEnabled = false;
        notifyListeners();
        return;
      }
      materialYouColors = colors;
    }
    materialYouEnabled = value;
    await _settings.setMaterialYouEnabled(value);
    notifyListeners();
  }

  Future<void> refreshMaterialYou() async {
    final colors = await _readMaterialYouColors();
    if (colors == null) return;
    materialYouColors = colors;
    materialYouSupported = true;
    notifyListeners();
  }

  Future<void> moveHistorySection(String id, int delta) async {
    final next = _moved(historySectionOrder, id, delta);
    if (next == null) return;
    historySectionOrder = next;
    await _settings.setHistorySectionOrder(next);
    notifyListeners();
  }

  Future<void> moveTrackingSection(String id, int delta) async {
    final next = _moved(trackingSectionOrder, id, delta);
    if (next == null) return;
    trackingSectionOrder = next;
    await _settings.setTrackingSectionOrder(next);
    notifyListeners();
  }

  Future<void> resetHistorySectionOrder() async {
    historySectionOrder = [...historySections];
    await _settings.setHistorySectionOrder(historySectionOrder);
    notifyListeners();
  }

  Future<void> resetTrackingSectionOrder() async {
    trackingSectionOrder = [...trackingSections];
    await _settings.setTrackingSectionOrder(trackingSectionOrder);
    notifyListeners();
  }

  List<String>? _moved(List<String> current, String id, int delta) {
    final from = current.indexOf(id);
    if (from < 0) return null;
    final to = (from + delta).clamp(0, current.length - 1).toInt();
    if (to == from) return null;
    final next = [...current];
    final value = next.removeAt(from);
    next.insert(to, value);
    return next;
  }

  Future<void> resetAll() async {
    await _settings.resetSettings();
    themeMode = ThemeMode.dark;
    themeKey = AppThemes.lucentOrng.key;
    locale = const Locale('pl');
    onboardingComplete = false;
    userName = '';
    unitSystem = UnitSystem.europe;
    hideOtherPlans = false;
    notificationsEnabled = true;
    persistentNotification = true;
    soundFastEnd = true;
    soundCycleStart = true;
    materialYouEnabled = false;
    ringAccentKey = AppAccents.amber.key;
    historySectionOrder = [...historySections];
    trackingSectionOrder = [...trackingSections];
    notifyListeners();
  }
}

class _ChannelNames {
  const _ChannelNames({
    required this.status,
    required this.statusDescription,
    required this.alerts,
    required this.alertsDescription,
  });

  final String status;
  final String statusDescription;
  final String alerts;
  final String alertsDescription;
}

const _channelNames = <String, _ChannelNames>{
  'pl': _ChannelNames(
    status: 'Status postu',
    statusDescription: 'Stały status postu w pasku powiadomień',
    alerts: 'Alerty faz postu',
    alertsDescription: 'Dźwięk na koniec postu i początek nowego postu',
  ),
  'en': _ChannelNames(
    status: 'Fasting status',
    statusDescription: 'Persistent fasting status in the notification bar',
    alerts: 'Fasting phase alerts',
    alertsDescription: 'Sound at the end of a fast and the start of a new fast',
  ),
  'hi': _ChannelNames(
    status: 'उपवास स्थिति',
    statusDescription: 'सूचना बार में लगातार उपवास स्थिति',
    alerts: 'उपवास चरण अलर्ट',
    alertsDescription: 'उपवास के अंत और नए उपवास की शुरुआत पर ध्वनि',
  ),
  'de': _ChannelNames(
    status: 'Fastenstatus',
    statusDescription:
        'Dauerhafter Fastenstatus in der Benachrichtigungsleiste',
    alerts: 'Fastenphasen-Hinweise',
    alertsDescription:
        'Ton am Ende des Fastens und beim Start eines neuen Fastens',
  ),
};
