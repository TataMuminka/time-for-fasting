# Czas na Post — architektura

## Cel

Offline'owy dziennik postu: bez sieci, kont, chmury, grup i płatności. Wszystko działa lokalnie.

## Warstwy

```
main.dart
└── app/bootstrap.dart
    ├── SharedPreferences → SettingsRepository
    ├── AppDatabase (drift/SQLite)      (główna baza: czas_na_post.sqlite)
    ├── repositories (Fast, Plan, Tracking, Settings)
    ├── controllers (App, Onboarding, Plan, Fast, Tracking)
    ├── BackupService (eksport/import JSON)
    ├── NotificationService
    └── runApp(EasyLocalization → CzasNaPostApp → MaterialApp.router)
```

`OnboardingController` nadal istnieje w bootstrapie, ale **nie ma tras onboardingu** i nie jest używany przy starcie. Aplikacja zawsze otwiera `/dashboard`.

### DI i stan

- `get_it` + `watch_it` (`di`).
- Kontrolery to `ChangeNotifier`; widoki `WatchingWidget` używają `watchIt<T>()`.
- Rejestracja w `bootstrap()` przed `runApp`.
- Brak globalnego `setState`; stan domenowy jest w kontrolerach.

### Baza

- SQLite (drift), plik `czas_na_post.sqlite` w katalogu dokumentów aplikacji.
- Encje: `Fast`, `Plan`, `PlanTemplate`, `WeightEntry`, `WaterEntry`, `ElectrolyteEntry`, `BloodEntry`, `BodyEntry`, `NoteEntry`, `ConfigEntry`, `FeedbackEntry`.
- `app_database.g.dart` generowany przez `dart run build_runner build`.

### Routing

`go_router`, start od razu na dashboardzie:

```
/dashboard
/fast/history
/plans
/plans/flexi
/tracking
/tracking/weight|blood|body
/notes
/settings
```

Ekrany wody i elektrolitów zostały usunięte z routingu w 0.3.0. Dane nadal istnieją w bazie i backupie.

- `initialLocation: '/dashboard'`.
- Brak `/boot`, `/welcome` i `/onboarding/*`.
- Ekrany etapów (`/fast/stages`, `/stages/:index`) usunięte w 0.4.0.
- Dolne menu ma 3 zakładki: `/dashboard`, `/fast/history`, `/tracking`.
- Plany (`/plans`) i ustawienia (`/settings`) są podstronami otwieranymi z ikon.
- Podstrony otwierane przez `context.push`, więc działają wstecz.
- Główne zakładki przełączane przez `context.go` (bez dokładania stosu).

### Nawigacja wstecz

Wspólny widget `AppBackButton` (`lib/shared/widgets/common.dart`):

1. Jeśli `context.canPop()` → `context.pop()`.
2. W przeciwnym razie → `context.go('/dashboard')`.

Używany na ekranach planów, ustawień i wszystkich podstronach dziennika. Dzięki temu żadnej podstrony nie trzeba zamykać przez ubicie aplikacji.

### Przepływ danych

1. UI wywołuje metodę kontrolera.
2. Kontroler zapisuje do repozytorium (SQLite/drift).
3. Kontroler aktualizuje pola i wywołuje `notifyListeners`.
4. `watchIt` przebudowuje widok.

Brak warstwy sieciowej. Repozytoria w `lib/data/db/repositories.dart` są jedynym miejscem kontaktu z bazą.

### Timer postu

- `FastController` trzyma aktywny `Fast` i `Timer.periodic(1s)`.
- `elapsed = now - start`.
- `FastStages.forElapsed` wybiera etap 0–9.
- Po przekroczeniu `targetHours` wysyłane jest jedno powiadomienie (jeśli włączone).
- Po restarcie aplikacji aktywny post jest odtwarzany z bazy.

### Start/stop postu

- Na dashboardzie nie ma osobnego przycisku start/stop.
- Cały pierścień jest opakowany w `InkWell`; dotknięcie wywołuje `FastController.startFast()` lub `stopFast()`.
- Pod pierścieniem jest podpowiedź „Dotknij pierścienia, aby rozpocząć/zakończyć”.

### Statystyki

- Dashboard nie pokazuje już serii/postów/godzin.
- Statystyki są na górze ekranu dziennika (`TrackingHomeScreen`) i korzystają z `FastController`.
- Prawy górny róg dashboardu otwiera plany; prawy górny róg dziennika otwiera ustawienia.

### Plany

- Model `Program` opisuje pojedynczy preset, nie program wielodniowy.
- `durationDays` zawsze zwraca `1` (kompatybilność ze starym kodem).
- Kategorie: `Flexi`, `Krótkie`, `Średnie`, `Zaawansowane`, `Długie`.
- Presety: Flexi; 11:13, 12:12, 13:11, 14:10, 15:9; 16:8, 17:7, 18:6, 19:5; 20:4, 21:3, 22:2, 23:1; 24h, 36h, 42h, 48h, 72h.
- `PlanController.startProgram` ustawia aktywny preset i `targetHours`; długie posty są jednorazowe (bez tygodniowego rytmu).
- **Flexi**: `FlexiPlanScreen` pozwala wybrać datę i godzinę startu oraz końca. `PlanController.startCustomPlan` zapisuje plan, a `FastController.startCustomFast` tworzy `Fast` z wybranym startem i `targetHours` wyliczonym z różnicy. Start w przyszłości jest obsługiwany jako post zaplanowany (odliczanie, anulowanie). Limit: 30 dni.
- **Historia**: `FastCalendar` zaznacza dni, których dotyczy post (także wielodniowy); wybór dnia filtruje listę.

### Backup

`BackupService` (`lib/data/services/backup_service.dart`) eksportuje wszystkie tabele bazy i ustawienia SharedPreferences do wersjonowanego JSON. Import:

1. waliduje format i wersję,
2. w jednej transakcji czyści i wypełnia wszystkie boxy (zachowując ID i relacje),
3. nadpisuje ustawienia,
4. kontrolery odświeżają widoki.

Eksport trafia do pliku tymczasowego i systemowego panelu udostępniania (`share_plus`). Import używa `file_picker` i wybiera plik JSON.

### Native bridge

Kanał: `com.proboszcz.czasnapost/native_bridge`.

| Metoda | Status |
|---|---|
| `isNotificationsAllowed` | zaimplementowane |
| `requestPermissionToSendNotifications` | zaimplementowane |
| `requestExactAlarmPermission` | zaimplementowane |
| `showNotificationConfigPage` | zaimplementowane |
| `updateContext` | zapis `context_data` w SharedPreferences |
| `setActiveGroupId` | zapis `active_group_id` (placeholder) |
| `drainPendingHistory` | pusty `{history:{}}` (placeholder) |
| `ackPendingHistory` | usuwa `pending_history` |
| `clearGroupNotifications` | placeholder |

`NativeBridge` w Darcie jest gotowy do rozbudowy o widgety i Wear.

### Powiadomienia

- `flutter_local_notifications`, kanały powiadomień:
  `fasting_reminder_channel`, `fasting_progress_channel`, `water_reminder_channel`, `messages`, `fasting_permanent_channel`.
- Na razie: natychmiastowe powiadomienie o ukończeniu postu.
- Do zrobienia: harmonogram przypomnień i odtwarzanie po reboot.

### Bezpieczeństwo i prywatność

- `allowBackup=false`.
- Brak `INTERNET` w release (debug/profile mają go dla Flutter tool).
- Brak analityki i reklam.
- Baza SQLite nie jest szyfrowana — do rozważenia przed dodaniem prawdziwych danych zdrowotnych.

### Rozszerzanie

Nowa funkcja:
1. Dodaj encję w `models.dart` (jeśli potrzebna) i uruchom build_runner.
2. Dodaj repozytorium w `repositories.dart`.
3. Dodaj kontroler w `features/<domena>/`.
4. Zarejestruj kontroler w `bootstrap`.
5. Dodaj trasę w `router.dart`.
6. Dodaj ekran i widgety.
7. Dodaj testy jednostkowe dla logiki.

Nie dodawaj sieci ani analityki — projekt ma pozostać offline.
