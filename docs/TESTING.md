# Testy — jak uruchamiać

**Stan na:** 2026-12-03
**Zakres:** 78 testów, `flutter analyze` bez uwag.

## Dwa poziomy

| Poziom | Co sprawdza | Wymaga |
|---|---|---|
| Widgetowe i jednostkowe (`test/*_test.dart`) | układ ekranów, tematy, tłumaczenia, jednostki, etapy, statystyki w pamięci | tylko `flutter test` |
| Schemat SQLite (`test/sqlite_schema_test.dart`) | 11 tabel drift, unikalność `uid`, sortowanie aktywnych postów, CRUD, znaczniki czasu | nic — `NativeDatabase.memory()` |
| Repozytoria SQLite (`test/sqlite_repositories_test.dart`) | cztery repozytoria na drift: posty, plany, szablony, dziennik | nic — `NativeDatabase.memory()` |
| Ustawienia (`test/settings_repository_test.dart`) | statystyki, `resetSettings`, `snapshot`/`replaceAll`, zgodność z kluczem `units` | nic |
| Backup (`test/backup_service_test.dart`) | eksport/import JSON na SQLite, regresja identyfikatorów, minimalny plik, odrzucanie uszkodzonych i za dużych | nic |

## Uruchomienie

```bash
export PATH="$HOME/opt/flutter/bin:$PATH"
flutter analyze
flutter test                       # wszystko (po pobraniu biblioteki)
flutter test test/data_layer_test.dart
```

## Co pokrywa `data_layer_test.dart`

- `FastRepository`: start, stop, edycja bez duplikatu, usuwanie, sortowanie, zamykanie osieroconych postów.
- `PlanRepository` i `PlanTemplateRepository`: aktywacja, dezaktywacja, edycja w miejscu, usuwanie, sortowanie.
- `TrackingRepository`: kolejność wpisów, usuwanie, `waterTodayMl` tylko z dzisiaj.
- `SettingsRepository`: liczniki statystyk, dni objęte postem przez północ, jednorazowa inicjalizacja z historii, `resetSettings` zachowujący statystyki i plan, `snapshot`/`replaceAll`, zgodność ze starym kluczem `units`.
- `BackupService`: pełny obieg eksport → import, import na świeżą bazę, nadpisywanie zamiast scalania, minimalny backup, odrzucanie uszkodzonych/obcych/przyszłych wersji i plików powyżej limitu.

Testy używają magazynu w pamięci (`memory:<id>`), więc nie dotykają danych aplikacji.

## Schemat SQLite

`lib/data/db/app_database.dart` definiuje 11 tabel drift, a `lib/data/db/repositories.dart` —
cztery repozytoria z API zgodnym z wcześniejszą warstwą.
Testy działają na bazie w pamięci, więc nie dotykają danych aplikacji.

Odczyty są **synchroniczne**, bo kontrolery i widżety czytają je z getterów. Każde
repozytorium trzyma migawkę w pamięci, wypełnianą przez `load()` i odświeżaną po każdym
zapisie; zapisy pozostają asynchroniczne, tak jak wcześniej. W etapie 3 `bootstrap()`
wywoła `load()` przy starcie i podmieni implementacje w DI.

Dwie kolumny mają inne nazwy niż w modelach, celowo: `NoteEntry.text` → `content` oraz
`ConfigEntry.key` → `configKey`. Getter o nazwie `text` przesłania metodę `text()`
z klasy `Table`, przez co generator drift zgłasza
`FunctionExpressionInvocationImpl is not a subtype of MethodInvocation`. Repozytoria
mapują te kolumny na pola modeli.

