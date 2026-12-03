# Przeniesienie projektu na inną maszynę

**Stan na:** 2026-11-19  
**Wersja:** `0.5.0+6` (hindi + niemiecki, mg/dL dla Europy)  
**Tag:** `v0.5.0`  
**Historia:** czysta — wszystkie zmiany 0.5.0 są zacommitowane

Projekt jest offline'owy i przenośny. Nie ma zależności od bezwzględnych ścieżek poza
`android/local.properties`, który Flutter generuje od nowa na każdej maszynie.

## 1. Co przenosić

| Element | Przenosić | Uwagi |
|---|---|---|
| `lib/`, `assets/`, `test/`, `android/`, `docs/`, `tools/` | **TAK** | źródła, tłumaczenia, testy, skrypty |
| `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml` | **TAK** | bez `pubspec.lock` wersje zależności mogą się zmienić |
| `*.md`, `PROJECT-MANIFEST.json` | **TAK** | dokumentacja i kontekst projektu |
| `.git/` | **TAK** | pełna historia i tagi; archiwum zawiera też niecommitowane zmiany |
| `review/` | **TAK** (opcjonalnie) | pakiet przeglądu 0.3.1, untracked |
| `build/` (2,7 GB) | **NIE** | artefakty, generowane |
| `.dart_tool/` (1,4 GB) | **NIE** | cache pub/Fluttera, generowane |
| `android/.gradle/`, `android/app/.cxx/` | **NIE** | cache Gradle/NDK |
| `.idea/`, `*.iml` | **NIE** | ustawienia IDE |
| `android/local.properties` | **NIE** | ścieżki do SDK konkretnej maszyny |
| `.flutter-plugins-dependencies` | **NIE** | generowane przez `flutter pub get` |
| `~/Projekty/Czas-na-Post-APK/` (342 MB) | opcjonalnie | archiwum APK do testów bez budowania |
| `~/Pobrane/Czas-na-Post-0.5.0-universal.apk` (64 MB) | opcjonalnie | najnowszy APK |
| dane z aplikacji (posty, wpisy, ustawienia) | przez eksport JSON | pliki bazy SQLite są prywatne dla aplikacji i nie przenoszą się między telefonami |

### Czego nie ma w repozytorium

- **Brak keystore i sekretów** — sprawdzone: w gicie nie ma `*.jks`, `*.keystore`,
  `key.properties`, `.env` ani plików z poświadczeniami.
- Release APK jest podpisany **kluczem debug** (wystarcza do testów). Klucz release
  trzeba będzie dopiero utworzyć przed publikacją w sklepie.
- Brak `INTERNET` w release; aplikacja nie wysyła danych na zewnątrz.

## 2. Sposób A — archiwum całości (zalecany)

Zawiera źródła, `.git`, `review/` i **wszystkie niecommitowane zmiany 0.5.0**.

```bash
cd ~/Projekty/czas-na-post
tools/export_project.sh
```

Domyślnie powstaje:

```text
~/Projekty/czas-na-post-transfer-0.5.0_6-<data>.tar.gz
```

Skrypt:

- wyklucza `build/`, `.dart_tool/`, cache Gradle/IDE i `android/local.properties`,
- nie nadpisuje istniejącego pliku,
- sprawdza integralność archiwum i wypisuje SHA-256.

Skopiuj archiwum na nową maszynę (pendrive, SMB, `scp` — bez chmury, jeśli dane mają
zostać lokalnie). Po skopiowaniu sprawdź sumę:

```bash
sha256sum czas-na-post-transfer-0.5.0_6-<data>.tar.gz
```

## 3. Sposób B — git bundle (gdy zmiany są zacommitowane)

`git bundle` przenosi historię i tagi, ale **nie przenosi niecommitowanych zmian ani
plików untracked** (`review/`, nowe tłumaczenia przed commitem). Najpierw sprawdź:

```bash
git status --short
```

Drzewo jest czyste po tagu `v0.5.0`:

```bash
cd ~/Projekty/czas-na-post
git bundle create ~/Projekty/czas-na-post.bundle --all
# na nowej maszynie:
git clone ~/Projekty/czas-na-post.bundle czas-na-post
```

Jeżeli są zmiany niecommitowane — użyj sposobu A albo najpierw je zacommituj.

## 4. Nowa maszyna — narzędzia

| Narzędzie | Wersja | Uwagi |
|---|---|---|
| Flutter | **3.47.9** (stable) | zawiera Dart 3.13.7 |
| JDK | **21** (Temurin 21.0.13+9) | Gradle 9.3.1 wymaga JDK 21 |
| Android SDK | **platform 36**, **build-tools 36**, platform-tools | `minSdk 32`, `targetSdk 36` |
| Gradle | wrapper **9.3.1** | pobierany przez `android/gradlew` przy pierwszym buildzie |
| RAM | 16 GB minimum | build używa ok. 4 GB; 32 GB wygodniejsze |

Instalacja Fluttera/JDK/Android SDK z oficjalnych archiwów lub menedżera pakietów.
Nie uruchamiaj `curl | sh`. Po instalacji:

```bash
export PATH="$HOME/opt/flutter/bin:$HOME/opt/jdk-21.0.13+9/bin:$HOME/opt/android-sdk/platform-tools:$PATH"
export ANDROID_HOME="$HOME/opt/android-sdk"
export ANDROID_SDK_ROOT="$HOME/opt/android-sdk"

flutter doctor -v
```

Oczekiwane: Flutter, Android toolchain, Android Studio (opcjonalnie) — bez błędów.
Jeśli ścieżki na nowej maszynie są inne, dostosuj `PATH`/`ANDROID_HOME`; nie kopiuj
starego `android/local.properties`.

## 5. Przywrócenie i weryfikacja

```bash
tar -xzf czas-na-post-transfer-0.5.0_6-<data>.tar.gz -C ~/Projekty
cd ~/Projekty/czas-na-post

export PATH="$HOME/opt/flutter/bin:$HOME/opt/jdk-21.0.13+9/bin:$HOME/opt/android-sdk/platform-tools:$PATH"
export ANDROID_HOME="$HOME/opt/android-sdk"
export ANDROID_SDK_ROOT="$HOME/opt/android-sdk"

flutter pub get
flutter analyze
flutter test
```

Oczekiwane wyniki:

```text
Got dependencies!
No issues found!
+47: All tests passed!
```

Opcjonalnie (pliki `*.g.dart` są w repo, więc nie jest to wymagane):

```bash
dart run build_runner build
```

Build release i APK:

```bash
tools/release_apk.sh
# ~/Pobrane/Czas-na-Post-0.5.0-universal.apk
```

Bez internetu, jeśli cache pub i Gradle są przeniesione lub wypełnione:

```bash
flutter pub get --offline
```

### Potwierdzenie działania archiwum

Archiwum zostało rozpakowane do czystego katalogu bez `build/`, `.dart_tool/` i
`local.properties`. Następnie wykonano:

- `flutter pub get --offline` — sukces,
- `flutter analyze` — `No issues found!`,
- `flutter test` — `47/47`,
- `flutter build apk --release` — sukces, APK 66,9 MB; `local.properties` odtworzone
  automatycznie.

## 6. Po przeniesieniu

1. `git status --short` — puste poza untracked `review/`.
2. `git log --oneline -3` i `git tag` — historia i tagi na miejscu.
3. Telefon: `adb devices`, potem
   `adb install -r ~/Pobrane/Czas-na-Post-0.5.0-universal.apk`.
4. Dane użytkownika: w aplikacji **Ustawienia → Dane → Eksport**, plik JSON przenieś
   na nowy telefon i zaimportuj. Nie kopiuj pliku `czas_na_post.sqlite` z katalogu prywatnego aplikacji.
5. Kopia APK (opcjonalnie): skopiuj cały `~/Projekty/Czas-na-Post-APK/` albo tylko
   `Czas-na-Post-0.5.0-universal.apk`.

SHA-256 obecnego APK:

```text
1e5d8bd720e6fd520c5ff353ac741a0e49516956758fbada9bfdb5aa8f8dc05e
```

## 7. Typowe problemy

| Objaw | Przyczyna / rozwiązanie |
|---|---|
| `SDK location not found` | ustaw `ANDROID_HOME`; Flutter odtworzy `android/local.properties` |
| Gradle pobiera dystrybucję | pierwszy build wymaga internetu (wrapper 9.3.1); później cache |
| `pub get` nie znajduje pakietów | brak sieci i brak cache — potrzebne połączenie lub kopia `~/.pub-cache` |
| `Unsupported class file major version` | zły JDK — użyj JDK 17 lub 21 (na tej maszynie zweryfikowano JDK 17) |
| dziwne błędy po kopiowaniu | `flutter clean` (usuwa tylko `build/` i `.dart_tool/`) i ponowny `flutter pub get` |
| APK się nie instaluje | sprawdź `minSdk 32` (Android 12L+) i podpis debug |

## 8. Historia przenosin

- **2026-11-01:** odtworzenie źródeł z backupu `czas_na_post-20261101-1705/`,
  weryfikacja sum, konfiguracja `local.properties`, `tools/dev_setup.sh`.
  Szczegóły: lokalne notatki `docs/internal/NEW-MACHINE.md` (nie są publikowane).
- **2026-11-19:** dodano `tools/export_project.sh` (archiwum z niecommitowanymi
  zmianami), zweryfikowano rozpakowanie, testy i build release na czystej kopii.
- **2026-11-19 (druga maszyna):** archiwum rozpakowane do
  `~/Projekty/Czas na Post/czas-na-post` (uwaga: ścieżka ze spacją, nie
  `~/Projekty/czas-na-post`). Środowisko: Flutter 3.47.9 w `~/opt/flutter`,
  JDK 17.0.21.1 w `~/opt/jdk-17`, Android SDK 36 z platform 36 i build-tools 36.0.0
  w `~/opt/android-sdk`. Zweryfikowano: `flutter pub get`, `flutter analyze`
  (0 issues), `flutter test` (47/47), `dart run build_runner build`,
  `flutter build apk --release` (66,9 MB), instalacja i start APK na emulatorze
  API 36 bez awarii. JDK 17 wystarcza — JDK 21 nie jest konieczny.
