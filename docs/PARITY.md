# Czas na Post — zakres funkcji

Legenda statusów:
- **DONE** — działa w aplikacji.
- **SCAFFOLD** — jest miejsce, model lub UI, brak pełnej logiki.
- **TODO** — do zrobienia.
- **N/A** — świadomie pominięte w wersji offline.

## Rdzeń

| Obszar | Status | Uwagi |
|---|---|---|
| Nazwa „Czas na Post”, package `com.proboszcz.czasnapost` | DONE | widoczna nazwa i Android label |
| Offline-first | DONE | brak sieci i analityki; release bez INTERNET |
| SQLite / drift (11 encji) | DONE | Fast, Plan, PlanTemplate, Weight, Water, Electrolyte, Blood, Body, Note, Config, Feedback |
| SharedPreferences | DONE | motyw, język, jednostki, powiadomienia; onboarding nieużywany |
| DI `get_it` + `watch_it` | DONE | kontrolery rejestrowane w bootstrap |
| `go_router` | DONE | start `/dashboard`, 10 tras |
| Motyw dark/light | DONE | spójny z projektem, nie pixel-perfect |
| Lokalizacja pl/en/hi/de | DONE | 334 klucze; 43 języki TODO |
| Start bez onboardingu | DONE | 0.2.0 — brak pytań 1–5 i ekranów powitalnych |

## Onboarding

| Ekran | Status | Uwagi |
|---|---|---|
| Welcome / Questions / Weight / Timeline / Experience / Calculating / PlanReady / StagesPreview | N/A | usunięte na początku projektu; kod pozostał, ale brak tras |
| Paywall / trial | N/A | offline, brak płatności |

## Nawigacja

| Funkcja | Status | Uwagi |
|---|---|---|
| Wejście do podstron | DONE | `context.push` |
| Powrót z planów | DONE | `AppBackButton` |
| Powrót z ustawień | DONE | `AppBackButton` |
| Powrót z podstron dziennika | DONE | `AppBackButton` na 6 ekranach |
| Fallback na dashboard | DONE | gdy nie ma stosu |
| Główne zakładki | DONE | 3 zakładki: Dziś, Historia, Dziennik |
| Plany i ustawienia | DONE | ikony w dashboardzie/dzienniku, bez zakładek |
| Swipe w lewo | DONE | Historia/Dziennik → dashboard |
| Zmiana planu podczas postu | DONE | zablokowana komunikatami |

## Post

| Funkcja | Status | Uwagi |
|---|---|---|
| Start/stop postu | DONE | tylko szeroki przycisk; pierścień nie jest klikalny |
| Pierścień postępu | DONE | CustomPainter, do 360 px, 40 px, paleta magenta→purple→blue→light blue |
| Wycentrowany blok dashboardu | DONE | pierścień, przycisk, start/koniec |
| Plakietka planu na dashboardzie | DONE | nazwa aktywnego planu, kliknięcie → plany |
| Godziny start/koniec postu | DONE | pod przyciskiem start/stop, edytowalne ołówkiem, dokładność do minut |
| Podsumowanie po zakończeniu | DONE | start, koniec, czas, ocena, szczegóły, zapis; bez pucharu |
| Ocena i szczegóły postu | DONE | `Fast.rating`, `Fast.note`, backup JSON |
| Ekran 10 etapów | N/A | usunięty w 0.4.0 |
| Wskaźnik etapu na pierścieniu | N/A | usunięty w 0.5.0; pierścień pokazuje czas i pozostało |
| Statystyki | DONE | 4 bloki 2×2, niezależne od historii, reset w Ustawieniach → Dane |
| Historia postów | DONE | dziennik dnia: przesuwany tydzień, pasek postępu, sekcje wpisów; pełna lista pod „Wszystko” |
| Edycja/usuwanie wpisów | DONE | identyfikatory nadaje baza, `uid` pozostaje stabilny |
| Kalendarz historii | DONE | duży kalendarz z ikony w nagłówku; wybór dnia |
| Wykresy postu | DONE | słupki 0–24 h, Tydzień/Miesiąc/Rok, „Wszystko” |
| Share | TODO | `share_plus` dodany |
| Konflikty planów | TODO | wykrywanie nakładających się postów |
| Notatka do postu | SCAFFOLD | model `NoteEntry.fastId` |

## Plany

| Funkcja | Status | Uwagi |
|---|---|---|
| Szybkie presety | DONE | 19 presetów w 5 kategoriach, siatka po 2 kafelki |
| Moje szablony | DONE | własna nazwa, godziny postu/jedzenia, edycja, usuwanie, zapis |
| Zapętlenie szablonu | DONE | post → jedzenie → automatyczny nowy post; stan w `Plan` |
| Przerwa na jedzenie | DONE | zielony pierścień, odliczanie, następny post, „Zakończ cykl” |
| Flexi | DONE | własny start i koniec, także zaplanowany (do 30 dni); bez szybkiego wyboru godzin |
| Krótkie 11:13–15:9 | DONE | 11:13 zgodnie z potwierdzeniem użytkownika |
| Średnie 16:8–19:5 | DONE | |
| Zaawansowane 20:4–23:1 | DONE | |
| Długie 24/36/42/48/72 h | DONE | jednorazowe presety |
| Programy 7/14/21/28 dni | N/A | usunięte na początku projektu |
| Tygodniowy rytm | N/A | zastąpiony presetami |
| Własne plany | TODO | model Plan/PlanTemplate gotowy |
| Szablony | TODO | model gotowy |
| Kalendarz/konflikty | TODO | |

## Dziennik

| Funkcja | Status | Uwagi |
|---|---|---|
| Waga | DONE | wpis, lista, wykres trendu, zmiana, delete |
| Woda | N/A | usunięta z UI w 0.3.0; dane w bazie/backupie |
| Elektrolity | N/A | usunięte z UI w 0.3.0; dane w bazie/backupie |
| Glukoza/ketony | DONE | wpis, lista, jeden wykres z dwiema liniami |
| Ciało | DONE | talia/biodra, lista |
| Notatki | DONE | wpis, lista, delete |
| Cele dzienne | SCAFFOLD | stałe w `AppConstants` |
| Jednostki kg/lb, cm/in, mmol/L/mg/dL | DONE | systemy Europa/UK/USA; konwersje i zapis kanoniczny |
| Health Connect | TODO | wymaga uprawnień i pluginu |
| Wykresy historyczne | DONE | Post, Krew i Waga; zakresy Tydzień/Miesiąc/Rok |
| Eksport/import backupu | DONE | JSON, wszystkie encje + ustawienia |
| Pomiary ciała | DONE | talia, biodra, klatka piersiowa, udo |

## Android

| Funkcja | Status | Uwagi |
|---|---|---|
| Powiadomienia kanały | DONE | 2 kanały: Fasting status i Fasting phase alerts |
| Ukrywanie pozostałych planów | DONE | przełącznik w Ustawieniach |
| Powiadomienie o końcu postu | DONE | natychmiastowe + dźwięk |
| Stałe powiadomienie o postępie | DONE | pasek powiadomień, chronometr i postęp |
| Przypomnienia cykliczne | TODO | `zonedSchedule`, exact alarms |
| Boot/timezone reschedule | TODO | |
| Widgety 3x | TODO | bridge gotowy, brak AppWidgetProvider |
| Wear OS | TODO | bridge `drainPendingHistory` placeholder |
| Deep linki | TODO | własny scheme |
| Uprawnienia POST_NOTIFICATIONS/exact alarm | DONE | manifest + natywny handler |
| `native_bridge` | DONE | powiadomienia, pętla, locale, Material You; drainPendingHistory placeholder |

## Świadomie pominięte (offline)

| Obszar | Status | Powód |
|---|---|---|
| Firebase Auth / Google Sign-In | N/A | brak kont i sieci |
| Cloud sync/backup | N/A | offline-first |
| Groups/chat | N/A | wymaga serwera i moderacji |
| Pro/IAP/paywall | N/A | brak płatności |
| Analityka | N/A | brak analityki |
| Onboarding | N/A | usunięty na początku projektu |
| Programy wielodniowe | N/A | zastąpione presetami |
| Health Connect | TODO | możliwe lokalnie, ale wymaga pluginu |
| 43 języki | CZĘŚCIOWO | na razie pl/en/hi/de |

## Jakość

| Element | Status |
|---|---|
| `flutter analyze` | DONE — 0 issues |
| Testy jednostkowe | DONE — 47/47 (etapy, presety, model czasu, statystyki, skale wykresów, układ widgetów, kolejność sekcji, gesty wykresów, Material You, akcenty, pola ciała, jednostki, tłumaczenia) |
| Testy warstwy danych | DONE — schemat, cztery repozytoria, ustawienia i backup na bazie w pamięci (31 testów) |
| Build APK release | DONE — 0.5.0+6, universal |
| Test APK na urządzeniu | TODO — 0.1.0 czeka na podłączenie telefonu |
| Testy widgetów | CZĘŚCIOWO — 22 testy, w tym skale i tydzień |
| Testy integracyjne | DONE — repozytoria, schemat, statystyki, eksport/import backupu; brakuje testów samego UI na urządzeniu |
| Accessibility | TODO |
| Dopracowanie wyglądu | TODO — spacing, typografia i animacje |
