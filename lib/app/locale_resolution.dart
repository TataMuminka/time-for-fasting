/// Language codes the app ships translations for.
const supportedLanguageCodes = <String>['pl', 'en', 'hi', 'de'];

/// Picks the interface language for a launch.
///
/// A language chosen in settings always wins. Otherwise the system language is
/// used when it is translated, and English is the fallback for everyone else.
String resolveInitialLocale({String? stored, required String system}) {
  if (stored != null && supportedLanguageCodes.contains(stored)) return stored;
  if (supportedLanguageCodes.contains(system)) return system;
  return 'en';
}
