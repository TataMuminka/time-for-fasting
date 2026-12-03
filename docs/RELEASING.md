# Wydawanie i publikacja

**Stan na:** 2026-12-03
**Decyzja właściciela:** publiczne repozytorium (GPL-3.0) + APK do pobrania.

## Raz na zawsze: klucz podpisujący

Release buduje się kluczem debug tylko lokalnie. APK publikowany musi być podpisany
własnym kluczem, bo klucz debug wygasa po roku i nie pozwala aktualizować aplikacji.

```bash
tools/gen_keystore.sh
```

Skrypt:

- pyta o hasło (wpisywane bez echa, minimum 12 znaków, nigdzie go nie zapisuje),
- tworzy `~/.config/czas-na-post/release.jks` (RSA 4096, ważność 10 000 dni),
- tworzy `android/key.properties` z pustymi polami haseł.

Po utworzeniu uzupełnij w `android/key.properties` pola `storePassword=` i `keyPassword=`
swoim hasłem. Plik jest w `.gitignore` i nigdy nie trafia do repozytorium.

**Zabezpiecz `release.jks` i hasło** (menedżer haseł, kopia offline). Utrata klucza
oznacza brak możliwości wydania aktualizacji dla zainstalowanej aplikacji — trzeba
byłoby publikować pod nowym `applicationId`.

Weryfikacja, że build użył właściwego klucza:

```bash
tools/release_apk.sh
"$ANDROID_HOME/build-tools/36.0.0/apksigner" verify --print-certs \
  build/app/outputs/flutter-apk/app-release.apk
```

Oczekiwane: `CN=Czas na Post`, a nie `CN=Android Debug`.

## Każde wydanie

1. Podbij `version:` w `pubspec.yaml` (np. `0.5.1+7` → `0.6.0+8`).
2. Dopisz sekcję w `CHANGELOG.md` z datą.
3. `flutter analyze` i `flutter test` — oba muszą być zielone.
4. `tools/release_apk.sh` — buduje **jeden uniwersalny APK** (wszystkie ABI w jednym
   pliku), kopiuje do `~/Pobrane/` i archiwum, wypisuje SHA-256. Podział na ABI nie jest
   wspierany: jedno wydanie to jeden plik, jedna suma i jeden link do pobrania.
5. Sprawdź uprawnienia: w APK release **nie może** być `INTERNET`.
6. Opublikuj APK w GitHub Releases razem z sumą SHA-256 i wpisem z changelogu.
7. Źródła dla danego wydania: `git archive --format=tar.gz --prefix=czas-na-post-<wersja>/ v<wersja> -o czas-na-post-<wersja>.tar.gz`.

## Czego nie publikować

| Plik | Dlaczego |
|---|---|
| `android/key.properties`, `*.jks`, `*.keystore` | sekrety podpisu (już w `.gitignore`) |
| `review/` | prywatne notatki właściciela (już w `.gitignore`) |
| `czas-na-post-transfer-*.tar.gz`, `*.bundle` | archiwa przenoszenia, zawierają pełną historię |
| `build/`, `.dart_tool/` | artefakty generowane (już w `.gitignore`) |

## Licencja i F-Droid

Aplikacja nie zawiera już własnościowych binariów. Wcześniejsza baza ObjectBox
(`libobjectbox-jni.so`, ObjectBox Binary Licence) została usunięta razem z migracją;
dane trzyma SQLite (`drift` + `sqlite3`, Apache-2.0 / public domain), kompilowany
ze źródeł.

Dzięki temu:

- licencja GPL-3.0 dla kodu aplikacji jest spójna z całością APK,
- nie ma przeszkody licencyjnej dla F-Droid; pozostaje przygotowanie metadanych
  i zgłoszenie do repozytorium F-Droid.
