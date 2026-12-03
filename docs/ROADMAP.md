# Czas na Post — roadmapa

## Zrobione w 0.5.0

- [x] Język hindi (pełne tłumaczenie interfejsu, nazwa aplikacji i kanały powiadomień).
- [x] Język niemiecki (pełne tłumaczenie, nazwa aplikacji i kanały powiadomień; wybór języka jako chipy).
- [x] Europa używa mg/dL dla glukozy (ketony nadal mmol/L); UK i USA bez zmian.
- [x] Nowe etykiety statystyk dziennika: Liczba postów, Najdłuższy pojedynczy post, Suma godzin postu, Dni w poście.
- [x] Usunięta zębatka ustawień z nagłówka Historii.
- [x] Kafelki statystyk dopasowują wysokość do dłuższych etykiet.
- [x] Testy 47/47, analyze 0, APK 0.5.0 universal.

## Zrobione w 0.4.0

- [x] Systemy jednostek Europa (kg/cm/mmol/L), UK (lb/in/mmol/L) i USA (lb/in/mg/dL).
- [x] Konwersje wagi, wymiarów ciała, glukozy i ketonów bez zmiany danych kanonicznych.
- [x] Przełącznik „Ukryj pozostałe plany”.
- [x] Elastyczne i Szablony na pełnej szerokości, Elastyczne nad Szablonami.
- [x] Domyślna kolejność Dziennika: Post, Krew, Waga, Więcej wpisów.
- [x] Naprawa dialogów liczbowych i tekstowych.
- [x] Testy 40/40, analyze 0, APK 0.4.0 universal.

## Zrobione w 0.3.0

- [x] Material You z pełnej palety tonalnej tapety (akcenty + neutralne tła).
- [x] Przycisk i pierścień używają koloru tapety, gdy Material You jest włączony.
- [x] Natychmiastowe doganianie pominiętych cykli pętli po powrocie do aplikacji.
- [x] Natywny alarm pętli nadrabia kilka faz po Doze/uśpieniu.
- [x] Pasek postępu powiadomienia odświeżany w tle (usługa + alarm).
- [x] Druga kategoria powiadomień „Fasting phase alerts”.
- [x] Pola klatka piersiowa i udo w pomiarach ciała.
- [x] Per-app language ustawia język zasobów aplikacji; systemowa nazwa w powiadomieniu nadal zależy od języka systemu.
- [x] Naprawiony błąd zamykania okna szablonu planu.
- [x] Testy 31/31, analyze 0, APK 0.3.0.

## Zrobione w 0.2.0

- [x] Pięć kolorów akcentu dla przycisku startu i pierścienia postu.
- [x] Wybór w Ustawieniach → Wygląd, zapisywany w preferencjach.
- [x] Kolor przycisku i gradient pierścienia zmieniają się razem.
- [x] Testy 30/30, analyze 0, APK 0.2.0.

## Zrobione w 0.1.0

- [x] Nowy, niezależny katalog i historia Git (`~/Projekty/czas-na-post`).
- [x] Nowy package Android `com.proboszcz.czasnapost`.
- [x] Domyślny Lucent Orng, ciepły pierścień i zegarowa ikona.
- [x] Wszystkie wcześniejsze funkcje projektu zachowane.
- [x] Testy 29/29, analyze 0, APK 0.1.0.

## Zrobione po 0.5.0

- [x] Testy warstwy danych (23 testy ObjectBox/SharedPreferences/backup, magazyn w pamięci).
- [x] Etap 1 migracji: zależności `drift` + `sqlite3`, schemat 11 tabel, cztery repozytoria SQLite z API zgodnym z ObjectBox, 20 testów na bazie w pamięci.
- [x] Etap 2 migracji: `ObjectBoxMigration` — kopiowanie wszystkich encji w jednej transakcji, przepięcie `NoteEntry.fastId`, weryfikacja liczby rekordów, archiwizacja starego katalogu, wycofanie przy błędzie; 5 testów (razem 95/95).
- [x] Naprawa importu backupu na świeżej instalacji (jawne ID odrzucane przez ObjectBox).
- [x] `LICENSE` — GPL-3.0.

## Najbliższe kroki

- [x] Test APK 0.4.0 na emulatorze Android 12.
- [ ] Test APK 0.5.0 na telefonie (hindi, mg/dL, etykiety, brak zębatki).
- [x] Dodać licencję FOSS przed publikacją na F-Droid.
- [x] **Decyzja: publiczne repo (GPL-3.0) + APK poza sklepem.**
- [x] Etap 3: `bootstrap()` otwiera `czas_na_post.sqlite`, DI korzysta z repozytoriów SQLite, `BackupService` przepisany (format JSON bez zmian), stare repozytoria usunięte.
- [x] Etap 4: **ObjectBox usunięty** — brak własnościowego binarium, licencja GPL-3.0 spójna z APK, F-Droid odblokowany licencyjnie. APK 0.6.0: 65,3 MB, `versionCode 8`.
- [ ] Metadane F-Droid i zgłoszenie do repozytorium (po weryfikacji 0.6.0 na telefonie).
- [ ] Migracja danych użytkownika: eksport JSON w 0.5.x → import w 0.6.0 (wersja nie czyta starej bazy).
- [x] Dodać język hindi (0.5.0).
- [x] Dodać język niemiecki (0.5.0).
- [ ] Dalsze różnicowanie wyglądu nowej gałęzi.
- [ ] Ewentualne widgety Android i Wear OS.

## Google Play — świadomie nieplanowane

Dystrybucja: publiczne repozytorium GPL-3.0 i uniwersalny APK w GitHub Releases.
Publikacja w Google Play **nie jest planowana**; aplikacja ma być dopieszczana, a nie
sprzedawana w sklepie.

Gdyby temat kiedyś wrócił, trzeba spełnić warunki, których dziś nie spełniamy:

- `AndroidManifest.xml` deklaruje `SCHEDULE_EXACT_ALARM` **oraz** `USE_EXACT_ALARM`.
  Play pozwala na `USE_EXACT_ALARM` tylko aplikacjom, których główną funkcją jest zegar
  alarmowy lub kalendarz; aplikacja do postu jest tu na granicy i wymagałaby deklaracji
  w formularzu uprawnień.
- Ścieżka proszenia o zgodę na dokładne alarmy (`NotificationService.requestExactAlarmPermission`)
  istnieje, ale **nie jest wywoływana** — dziś działa dzięki automatycznemu nadaniu
  `USE_EXACT_ALARM` na Androidzie 13+. Po jego usunięciu trzeba by prosić o
  `SCHEDULE_EXACT_ALARM` przy pierwszym starcie pętli i obsłużyć odmowę alarmem
  niedokładnym zamiast braku alarmu.
- Dodatkowo wymagane: podpis release własnym kluczem (`docs/RELEASING.md`), formularz
  „Data safety”, aktualny `targetSdk` oraz oświadczenie, że aplikacja nie jest wyrobem
  medycznym.

Dla F-Droid i GitHub Releases powyższe punkty nie mają znaczenia.
