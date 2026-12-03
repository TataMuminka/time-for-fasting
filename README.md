# Czas na Post / Time for Fasting

Osobisty, **offline'owy** dziennik postu o nazwie **Czas na Post** (PL) / **Time for Fasting** (EN). Katalog projektu: `czas_na_post`. Aplikacja nie zawiera sieci, kont, chmury, płatności ani analityki.

## Status

- ✅ Projekt Flutter tworzy się i buduje APK debug.
- ✅ `flutter analyze` — brak błędów.
- ✅ Testy — 70/70 przechodzi (47 widgetowych/jednostkowych + 23 warstwy danych).
- ✅ Działa offline: SQLite (drift), SharedPreferences, brak sieci i analityki.
- ✅ Release nie ma uprawnienia `INTERNET`; debug APK Fluttera ma je tylko dla hot reloadu.
- ✅ Start bezpośrednio do dashboardu — onboarding został usunięty.
- ✅ 3 zakładki: Dziś, Historia, Dziennik.
- ✅ Dashboard: wycentrowany „Czas na Post” i cały blok, większy pierścień (do 360 px, 40 px), paleta magenta→purple→blue→light blue, start/stop tylko przyciskiem, data i godzina start/koniec.
- ✅ Po zakończeniu postu: podsumowanie z oceną i szczegółami, bez pucharu.
- ✅ Plany w siatce po 2 kafelki + własne szablony (dodaj/edytuj/usuń) z opcją zapętlenia post → jedzenie → nowy post.
- ✅ Edycja startu/końca postu ołówkiem (do minut), blokada zmiany planu podczas postu, swipe/back do dashboardu i statystyki 2×2.
- ✅ Historia dnia: przesuwany tydzień, kalendarz, pasek postępu i sekcje Post / Krew / Waga / Notatki. Pełna lista postów pod „Wszystko”.
- ✅ Statystyki niezależne od historii, reset w Ustawieniach → Dane.
- ✅ Zapętlenie z zielonym odliczaniem jedzenia, dźwiękami i stałym powiadomieniem o postępie.
- ✅ 0.2.0: 5 kolorów akcentu dla przycisku i pierścienia, na tle nowego niezależnego projektu `com.proboszcz.czasnapost`.
- ✅ 0.3.0: Material You z pełnej palety tapety, doganianie pętli w tle, odświeżany pasek powiadomienia, druga kategoria alertów faz, klatka piersiowa i udo.
- ✅ 0.4.0: systemy jednostek Europa/UK/USA, ukrywanie pozostałych planów, pełna szerokość Elastycznego i Szablonów.
- ✅ 0.5.0: języki hindi i niemiecki, mg/dL dla glukozy w Europie, nowe etykiety statystyk dziennika.
- ✅ Dziennik: statystyki 2×2, wykresy Post / Krew / Waga (Tydzień/Miesiąc/Rok), ustawienia pod trybikiem.
- ✅ Szybkie plany: Flexi (własny start/koniec, do 999 h), krótkie, średnie, zaawansowane i długie posty. Szablony także do 999 h.
- ✅ Historia z przesuwanym tygodniem i większym kalendarzem.
- ✅ Wykresy postu, wagi, glukozy i ketonów; wspólny wykres krwi z dwiema liniami.
- ✅ Równe szerokości przycisków Anuluj/Zapisz w dialogach.
- ✅ 0.1.0: nowa niezależna tożsamość wizualna (Lucent Orng, ciepły pierścień, zegar) i package.
- ✅ 0.2.0: pięć kolorów akcentu dla głównego przycisku i pierścienia.
- ✅ Nazwa aplikacji zmienia się z językiem: **Czas na Post** / **Time for Fasting** / **समय उपवास का** / **Zeit zum Fasten**.
- ℹ️ Systemowa nazwa aplikacji w nagłówku powiadomienia zależy od języka systemu (tak działa Android); treść powiadomienia i kategorie podążają za językiem aplikacji.
- ✅ 5 motywów OpenCode w ustawieniach: Carbonfox, Rose Pine, Lucent Orng, Ayu i Material (jasny/ciemny, bez AMOLED).
- ✅ Eksport/import backupu JSON między telefonami.
- 🚧 Do zrobienia: pełna parność wizualna 1:1, widgety Android, Wear OS, Excel.

## Dokumentacja

| Plik | Co zawiera |
|---|---|
| `CHANGELOG.md` | Historia zmian i decyzji wersji |
| `docs/ROADMAP.md` | Priorytety P0/P1/P2 i definicja 1.0 |
| `docs/ARCHITECTURE.md` | Warstwy, DI, baza SQLite, routing, native bridge |
| `docs/PARITY.md` | Zakres funkcji i status implementacji |
| `docs/MOVING.md` | Przenoszenie projektu: archiwum, nowa maszyna, weryfikacja |
| `docs/TESTING.md` | Jak uruchamiać testy i co pokrywają |
| `docs/RELEASING.md` | Klucz podpisujący, proces wydania, czego nie publikować |
| `LICENSE` | GPL-3.0 (kod aplikacji) |

## Wymagania

- Flutter 3.47.9 / Dart 3.13.7 (lub kompatybilny)
- JDK 17 lub 21 (na tej maszynie zweryfikowano 17.0.21.1 z Gradle 9.3.1 i AGP 9.1.0)
- Android SDK 36, build-tools 36
- Android 12L+ (`minSdk 32`)

## Uruchomienie

```bash
export PATH="$HOME/opt/flutter/bin:$HOME/opt/jdk-21.0.13+9/bin:$HOME/opt/android-sdk/platform-tools:$PATH"
export ANDROID_HOME="$HOME/opt/android-sdk"
export ANDROID_SDK_ROOT="$HOME/opt/android-sdk"

cd czas-na-post
flutter pub get
dart run build_runner build
flutter run
```

Build APK:

```bash
flutter build apk --debug
# build/app/outputs/flutter-apk/app-debug.apk
```

## Dokumenty robocze

Przekazówka dla agenta, stan projektu i notatki o maszynie są trzymane lokalnie
w `docs/internal/` i nie trafiają do repozytorium (katalog jest w `.gitignore`).

## Licencja

Kod aplikacji: **GNU General Public License v3.0** — pełny tekst w `LICENSE`.

Baza danych: SQLite przez `drift` (Apache-2.0) i `sqlite3` (public domain, kompilowany
ze źródeł). Aplikacja nie zawiera żadnych własnościowych binariów ani zależności
sieciowych, więc licencja GPL-3.0 jest spójna z całym APK.

## APK po każdej wersji

Po podbiciu wersji w `pubspec.yaml`:

```bash
tools/release_apk.sh
```

Skrypt buduje jeden uniwersalny APK i kopiuje:

```text
~/Pobrane/Czas-na-Post-<wersja>-universal.apk
~/Projekty/Czas-na-Post-APK/Czas-na-Post-<wersja>-universal.apk
```

Podział ABI tylko na żądanie:

```bash
tools/release_apk.sh --split
```

Testy:

```bash
flutter analyze
flutter test
```

Skróty:

```bash
tools/dev_setup.sh   # pub get + build_runner + analyze + test
tools/dev_stop.sh    # zwalnia Gradle/Kotlin/emulator
tools/export_project.sh
```

## Struktura

```
lib/
├── app/                 # bootstrap, router, theme, AppController
├── data/
│   ├── models/          # modele domenowe
│   ├── db/              # schemat drift, repozytoria SQLite, mapowanie wierszy
│   ├── repositories/    # SettingsRepository (SharedPreferences)
│   └── services/        # backup JSON, powiadomienia, native bridge
├── features/
│   ├── onboarding/      # nieużywany (start = dashboard)
│   ├── fasting/         # timer, ring, 10 etapów, historia
│   ├── plans/           # szybkie presety postu
│   ├── tracking/        # dziennik: wykresy Post/Krew/Waga, wpisy ciała i notatek
│   └── settings/        # motyw, język, jednostki, dane
├── shared/widgets/      # AppCard, OptionCard, FastRing, Sparkline, bottom nav
└── main.dart
assets/
├── translations/        # pl.json, en.json
└── markdown/            # placeholdery treści etapów
docs/
├── ARCHITECTURE.md
├── PARITY.md
├── ROADMAP.md
├── HANDOFF.md
├── MOVING.md
tools/
├── dev_setup.sh
├── dev_stop.sh
├── export_project.sh
```

## Architektura w skrócie

- **Flutter + Material 3**, `go_router`, `watch_it` + `get_it`.
- **SQLite (drift)** jako źródło prawdy offline; 11 tabel w `lib/data/db/app_database.dart`.
- **SharedPreferences** dla ustawień (motyw, język, jednostki, powiadomienia).
- **Kontrolery** (`ChangeNotifier`) rejestrowane w `get_it` i obserwowane przez `watch_it`.
- **Offline-first**: brak warstwy sieciowej; wszystkie funkcje działają lokalnie.
- **Native bridge** `com.proboszcz.czasnapost/native_bridge` — miejsce na widgety, powiadomienia i Wear w przyszłości.

## Dopracowanie wyglądu

Aktualny wygląd jest rozwijany (ciemny motyw, pierścień postu, karty). Dalsze prace obejmują dopracowanie spacingów, typografii i animacji.

Zakres funkcji znajdziesz w `docs/PARITY.md`.

## Zastrzeżenie

Aplikacja nie jest wyrobem medycznym i nie stanowi porady medycznej. Kod: GPL-3.0 (patrz `LICENSE`), szczegóły licencyjne zależności w sekcji **Licencja** powyżej.
