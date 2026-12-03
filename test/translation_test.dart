import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _locales = ['en', 'hi', 'de'];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Map<String, dynamic> load(String code) =>
      jsonDecode(File('assets/translations/$code.json').readAsStringSync())
          as Map<String, dynamic>;

  test('every locale has the same keys as Polish', () {
    final pl = load('pl');
    for (final code in _locales) {
      expect(
        load(code).keys.toSet(),
        pl.keys.toSet(),
        reason: 'locale $code differs from pl',
      );
    }
  });

  test('placeholders match the Polish source', () {
    final pl = load('pl');
    final placeholder = RegExp(r'\{\}');
    for (final code in _locales) {
      final other = load(code);
      for (final entry in pl.entries) {
        expect(
          placeholder.allMatches(other[entry.key] as String).length,
          placeholder.allMatches(entry.value as String).length,
          reason: '$code is missing a placeholder in ${entry.key}',
        );
      }
    }
  });

  test('no translation is empty', () {
    for (final code in ['pl', ..._locales]) {
      final entries = load(code);
      for (final entry in entries.entries) {
        expect(
          (entry.value as String).trim(),
          isNotEmpty,
          reason: '$code has an empty value for ${entry.key}',
        );
      }
    }
  });

  testWidgets('easy_localization resolves every locale asset', (tester) async {
    for (final code in _locales) {
      final data = await const RootBundleAssetLoader().load(
        'assets/translations',
        Locale(code),
      );
      expect(data, isNotNull, reason: code);
      expect((data!['app_name'] as String).trim(), isNotEmpty, reason: code);
    }

    final hi = await const RootBundleAssetLoader().load(
      'assets/translations',
      const Locale('hi'),
    );
    expect(hi?['total_fasts'], 'उपवास की संख्या');

    final de = await const RootBundleAssetLoader().load(
      'assets/translations',
      const Locale('de'),
    );
    expect(de?['total_fasts'], 'Anzahl der Fasten');
  });
}
