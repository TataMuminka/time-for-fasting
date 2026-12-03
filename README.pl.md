# Czas na Post · Time for Fasting

**Offline'owy dziennik postu na Androida.** Bez konta, chmury i analityki —
historia postów zostaje na Twoim telefonie.

<img src="docs/screenshots/dashboard.png" width="260" alt="Dashboard"> <img src="docs/screenshots/plans.png" width="260" alt="Plany postu"> <img src="docs/screenshots/journal.png" width="260" alt="Dziennik">

## Co robi

- **Start i stop postu jednym przyciskiem**, z edytowalnym startem i końcem co do minuty.
- **19 planów postu** w czterech grupach (krótkie 11:13–15:9, średnie 16:8–19:5, zaawansowane 20:4–23:1, długie 24–72 h) oraz **Elastyczne** z dowolnym startem i końcem, do 999 h.
- **Własne szablony** z zapętleniem: post → okno jedzenia → kolejny post, odtwarzane po restarcie aplikacji.
- **Historia dnia**: przesuwany tydzień, kalendarz, pasek postępu i sekcje Post / Krew / Waga / Notatki.
- **Dziennik**: statystyki (liczba postów, najdłuższy post, suma godzin, dni w poście) oraz wykresy postu, glukozy i ketonów, wagi — tydzień, miesiąc, rok albo cały okres.
- **Motywy**: pięć palet w wersji jasnej i ciemnej, obsługa Material You, interfejs po polsku, angielsku, hindi i niemiecku.
- **Backup**: eksport wszystkiego do pliku JSON i import na innym telefonie.

Wszystko działa bez sieci — wersja release nie prosi nawet o uprawnienie `INTERNET`.

## Instalacja

Pobierz APK z sekcji [Releases](../../releases/latest) albo zbuduj samodzielnie.
Wymagany Android 12L (API 32) lub nowszy.

```bash
adb install -r Czas-na-Post-<wersja>-universal.apk
```

## Budowanie ze źródeł

Wymagania: Flutter 3.47.9 (Dart 3.13.7), JDK 17 lub 21, Android SDK 36 z build-tools 36.

```bash
flutter pub get
dart run build_runner build        # generowanie kodu drift
flutter analyze
flutter test
flutter build apk --release        # jeden uniwersalny APK na wszystkie ABI
```

Release jest podpisany kluczem debug, dopóki `android/key.properties` nie wskaże
własnego keystore; tworzy go [`tools/gen_keystore.sh`](tools/gen_keystore.sh).
Szczegóły w [`docs/RELEASING.md`](docs/RELEASING.md).

## Dane i prywatność

- Dane leżą w lokalnej bazie SQLite (`czas_na_post.sqlite`); aplikacja nie ma warstwy sieciowej, kont ani telemetrii.
- `Ustawienia → Dane` eksportuje i importuje wersjonowany backup JSON.
- Odinstalowanie usuwa dane aplikacji, więc najpierw zrób eksport.

## Języki

Polski, angielski, hindi i niemiecki. Przy pierwszym uruchomieniu interfejs idzie
za językiem systemu, a gdy ten nie jest obsługiwany — po angielsku. Wybór z
Ustawień jest zapamiętywany.

> **Uwaga:** polski i angielski są językami podstawowymi. Tłumaczenia **hindi i niemieckie są nowe i eksperymentalne** — miejscami mogą się jeszcze zdarzyć błędne sformułowania, odmiana lub układ. Poprawki i zgłoszenia są mile widziane.

## Stan projektu

Wersja 0.6.6 — `flutter analyze` bez uwag, 91 testów przechodzą, CI uruchamia oba
przy każdym pushu. Historia zmian w [`CHANGELOG.md`](CHANGELOG.md), plan w
[`docs/ROADMAP.md`](docs/ROADMAP.md).

## Dokumentacja

| Plik | Zawartość |
|---|---|
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Warstwy, DI, baza, routing |
| [`docs/PARITY.md`](docs/PARITY.md) | Macierz funkcji i status |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Priorytety i następne kroki |
| [`docs/TESTING.md`](docs/TESTING.md) | Jak uruchamiać testy i co pokrywają |
| [`docs/RELEASING.md`](docs/RELEASING.md) | Klucz podpisujący, proces wydania, czego nie publikować |
| [`docs/MOVING.md`](docs/MOVING.md) | Przenoszenie projektu na inną maszynę |
| [`docs/SECURITY-VERIFICATION.md`](docs/SECURITY-VERIFICATION.md) | Notatki z weryfikacji narzędzi |
| [`README.md`](README.md) | English version |

## Licencja

Kod aplikacji: **GPL-3.0** — pełny tekst w [`LICENSE`](LICENSE).

Baza danych: SQLite przez [`drift`](https://pub.dev/packages/drift) (Apache-2.0)
i [`sqlite3`](https://pub.dev/packages/sqlite3) (public domain, kompilowany ze
źródeł). Aplikacja nie zawiera własnościowych binariów, więc GPL-3.0 obejmuje
cały APK.

Aplikacja nie jest wyrobem medycznym i nie stanowi porady medycznej.
