import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:czas_na_post/app/theme.dart';

void main() {
  group('OpenCode themes', () {
    test(
      'contains the five copied palettes and no pure-black AMOLED theme',
      () {
        expect(AppThemes.all.map((theme) => theme.key), [
          'carbonfox',
          'rosepine',
          'lucent-orng',
          'ayu',
          'material',
        ]);
        for (final option in AppThemes.all) {
          expect(option.backgroundFor(Brightness.dark), isNot(Colors.black));
          expect(option.backgroundFor(Brightness.light), isNot(Colors.black));
        }
      },
    );

    test('theme builds use the selected primary and background', () {
      final dark = AppTheme.dark(option: AppThemes.rosePine);
      expect(dark.colorScheme.primary, AppThemes.rosePine.dark.primary);
      expect(
        dark.scaffoldBackgroundColor,
        AppThemes.rosePine.backgroundFor(Brightness.dark),
      );
      final light = AppTheme.light(option: AppThemes.material);
      expect(light.colorScheme.primary, AppThemes.material.light.primary);
    });

    test('Material You accents override the base theme accents', () {
      final colors = MaterialYouColors([
        ...List<int>.filled(13, 0xFFFF6B00),
        ...List<int>.filled(13, 0xFF00A86B),
        ...List<int>.filled(13, 0xFF0066FF),
        ...List<int>.filled(13, 0xFF202020),
        ...List<int>.filled(13, 0xFF303030),
      ]);
      final dark = AppTheme.dark(
        option: AppThemes.rosePine,
        materialYou: colors,
      );
      expect(dark.colorScheme.primary, isNot(AppThemes.rosePine.dark.primary));
      expect(dark.colorScheme.secondary, isNot(AppThemes.rosePine.dark.accent));
      expect(
        dark.scaffoldBackgroundColor,
        isNot(AppThemes.rosePine.backgroundFor(Brightness.dark)),
      );

      final light = AppTheme.light(
        option: AppThemes.material,
        materialYou: colors,
      );
      expect(
        light.scaffoldBackgroundColor,
        isNot(AppThemes.material.backgroundFor(Brightness.light)),
      );
    });

    test('contains five dashboard/ring accents and defaults to amber', () {
      expect(AppAccents.all.map((accent) => accent.key), [
        'amber',
        'teal',
        'blue',
        'rose',
        'green',
      ]);
      expect(AppAccents.byKey(null).key, 'amber');
      expect(AppAccents.byKey('teal').color, const Color(0xFF0F9D9D));
    });

    test('legacy accent setting maps to a theme', () {
      expect(AppThemes.legacyAccentKey('teal'), 'ayu');
      expect(AppThemes.legacyAccentKey('orange'), 'lucent-orng');
      expect(AppThemes.legacyAccentKey('blue'), 'lucent-orng');
      expect(AppThemes.legacyAccentKey('unknown'), 'lucent-orng');
    });
  });
}
