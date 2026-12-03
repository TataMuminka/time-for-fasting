import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/constants.dart';
import '../../app/controllers/app_controller.dart';
import '../../app/theme.dart';
import '../../shared/units.dart';
import '../../data/services/notification_service.dart';
import '../fasting/fast_controller.dart';
import '../../shared/widgets/common.dart';

class _LanguageOption {
  const _LanguageOption(this.code, this.label);

  final String code;
  final String label;
}

const _languages = [
  _LanguageOption('pl', 'Polski'),
  _LanguageOption('en', 'English'),
  _LanguageOption('hi', 'हिन्दी'),
  _LanguageOption('de', 'Deutsch'),
];

class SettingsScreen extends WatchingWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = watchIt<AppController>();
    final theme = Theme.of(context);
    final messenger = ScaffoldMessenger.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text('settings'.tr()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SectionTitle('appearance'.tr()),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'theme'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_outlined),
                      label: Text('dark'.tr()),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_outlined),
                      label: Text('light'.tr()),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.settings_suggest_outlined),
                      label: Text('system'.tr()),
                    ),
                  ],
                  selected: {app.themeMode},
                  onSelectionChanged: (selection) =>
                      app.setThemeMode(selection.first),
                ),
                const Divider(height: 24),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.auto_awesome_outlined),
                  value: app.materialYouEnabled,
                  onChanged: app.materialYouSupported
                      ? (value) async {
                          await app.setMaterialYouEnabled(value);
                          await di<FastController>().refreshNotifications();
                        }
                      : null,
                  title: Text('material_you'.tr()),
                  subtitle: Text(
                    app.materialYouSupported
                        ? 'material_you_subtitle'.tr()
                        : 'material_you_unsupported'.tr(),
                  ),
                ),
                if (app.materialYouEnabled &&
                    app.materialYouColors != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 4),
                    child: Row(
                      children: [
                        _MaterialYouDot(
                          color: app.materialYouColors!
                              .schemeFor(theme.brightness)
                              .primary,
                        ),
                        const SizedBox(width: 5),
                        _MaterialYouDot(
                          color: app.materialYouColors!
                              .schemeFor(theme.brightness)
                              .secondary,
                        ),
                        const SizedBox(width: 5),
                        _MaterialYouDot(
                          color: app.materialYouColors!
                              .schemeFor(theme.brightness)
                              .tertiary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'material_you_active'.tr(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                if (app.materialYouEnabled)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 19,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'material_you_replaces_themes'.tr(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.72,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Text(
                    'app_theme'.tr(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'app_theme_subtitle'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final option in AppThemes.all)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ThemeChoice(
                        option: option,
                        selected: app.themeKey == option.key,
                        onTap: () => app.setAppTheme(option.key),
                      ),
                    ),
                ],
                const SizedBox(height: 18),
                Text(
                  'ring_accent'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ring_accent_subtitle'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 10),
                Opacity(
                  opacity: app.materialYouEnabled ? 0.45 : 1,
                  child: IgnorePointer(
                    ignoring: app.materialYouEnabled,
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        for (final accent in AppAccents.all)
                          _AccentChoice(
                            accent: accent,
                            selected: app.ringAccentKey == accent.key,
                            onTap: () async {
                              await app.setRingAccent(accent.key);
                              await di<FastController>().refreshNotifications();
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                if (app.materialYouEnabled) ...[
                  const SizedBox(height: 8),
                  Text(
                    'ring_accent_material_you_note'.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'language'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final language in _languages)
                      ChoiceChip(
                        label: Text(language.label),
                        selected: app.locale.languageCode == language.code,
                        showCheckmark: false,
                        onSelected: (_) async {
                          final code = language.code;
                          await app.setLocale(Locale(code));
                          if (!context.mounted) return;
                          await context.setLocale(Locale(code));
                          await di<FastController>().refreshNotifications();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'languages_experimental'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'unit_system'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'unit_system_subtitle'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<UnitSystem>(
                  segments: [
                    ButtonSegment(
                      value: UnitSystem.europe,
                      label: Text('unit_system_europe'.tr()),
                    ),
                    ButtonSegment(
                      value: UnitSystem.uk,
                      label: Text('unit_system_uk'.tr()),
                    ),
                    ButtonSegment(
                      value: UnitSystem.us,
                      label: Text('unit_system_us'.tr()),
                    ),
                  ],
                  selected: {app.unitSystem},
                  onSelectionChanged: (selection) =>
                      app.setUnitSystem(selection.first),
                ),
                const SizedBox(height: 8),
                Text(
                  app.measurementUnits.summary,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionTitle('plans'.tr()),
          AppCard(
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: app.hideOtherPlans,
              onChanged: app.setHideOtherPlans,
              title: Text('hide_other_plans'.tr()),
              subtitle: Text('hide_other_plans_subtitle'.tr()),
            ),
          ),
          const SizedBox(height: 14),
          SectionTitle('notifications'.tr()),
          AppCard(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: app.notificationsEnabled,
                  onChanged: (value) async {
                    if (value) {
                      final granted = await di<NotificationService>()
                          .requestPermission();
                      if (!granted) {
                        // Keep the switch off: claiming notifications are on
                        // while Android blocks them would be a lie.
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('notifications_blocked'.tr()),
                          ),
                        );
                        return;
                      }
                    }
                    await app.setNotificationsEnabled(value);
                  },
                  title: Text('notifications_enabled'.tr()),
                  subtitle: Text('notifications_subtitle'.tr()),
                ),
                const Divider(height: 16),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: app.persistentNotification,
                  onChanged: app.setPersistentNotification,
                  title: Text('persistent_notification'.tr()),
                  subtitle: Text('persistent_notification_subtitle'.tr()),
                ),
                const Divider(height: 16),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: app.soundFastEnd,
                  onChanged: app.setSoundFastEnd,
                  title: Text('sound_fast_end'.tr()),
                  subtitle: Text('sound_fast_end_subtitle'.tr()),
                ),
                const Divider(height: 16),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: app.soundCycleStart,
                  onChanged: app.setSoundCycleStart,
                  title: Text('sound_cycle_start'.tr()),
                  subtitle: Text('sound_cycle_start_subtitle'.tr()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionTitle('data'.tr()),
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.storage_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text('data_and_backup'.tr()),
              subtitle: Text('data_and_backup_subtitle'.tr()),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/data'),
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            color: theme.colorScheme.primary.withValues(alpha: 0.08),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'about'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${'app_name'.tr()} ${AppConstants.appVersion}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'about_description'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 17,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'about_no_tracking'.tr(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppThemeOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final palette = brightness == Brightness.dark ? option.dark : option.light;
    final background = option.backgroundFor(brightness);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? palette.primary
                  : palette.ink.withValues(alpha: 0.14),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              _ThemeDot(color: palette.primary),
              const SizedBox(width: 5),
              _ThemeDot(color: palette.accent),
              const SizedBox(width: 5),
              _ThemeDot(color: palette.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: palette.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final AppAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: accent.nameKey.tr(),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accent.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? theme.colorScheme.onSurface
                  : Colors.transparent,
              width: 2.5,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: accent.color.withValues(alpha: 0.35),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: selected
              ? Icon(Icons.check, size: 20, color: accent.onColor)
              : null,
        ),
      ),
    );
  }
}

class _MaterialYouDot extends StatelessWidget {
  const _MaterialYouDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
        ),
      ),
    );
  }
}

class _ThemeDot extends StatelessWidget {
  const _ThemeDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
    );
  }
}
