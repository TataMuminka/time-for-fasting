import 'package:czas_na_post/app/locale_resolution.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a language chosen in settings wins over the system', () {
    expect(resolveInitialLocale(stored: 'de', system: 'pl'), 'de');
    expect(resolveInitialLocale(stored: 'hi', system: 'en'), 'hi');
  });

  test('unknown stored values are ignored', () {
    expect(resolveInitialLocale(stored: 'fr', system: 'de'), 'de');
    expect(resolveInitialLocale(stored: '', system: 'pl'), 'pl');
  });

  test('without a saved choice the system language is used when translated', () {
    for (final code in supportedLanguageCodes) {
      expect(resolveInitialLocale(system: code), code);
    }
  });

  test('unsupported system languages fall back to English', () {
    expect(resolveInitialLocale(system: 'fr'), 'en');
    expect(resolveInitialLocale(system: 'ja'), 'en');
    expect(resolveInitialLocale(system: 'pt'), 'en');
  });
}
