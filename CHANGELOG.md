# Changelog — Czas na Post / Time for Fasting

## 0.7.1+16 — 2026-12-24

### Naprawione
- **System nie kończy już aplikacji po wyczerpaniu limitu usługi w tle.** Usługa pierwszoplanowa miała typ `dataSync`, który od Androida 15 może działać łącznie 6 godzin w ciągu doby; po przekroczeniu limitu system zamykał proces wyjątkiem `ForegroundServiceDidNotStopInTimeException` (zgłoszenie z Androida 17, targetSdk 36). Usługa ma teraz typ `specialUse` — właściwy dla stałego licznika postu — więc limit jej nie dotyczy. Dodano też `onTimeout`, który zatrzymuje usługę w wyznaczonym czasie, zostawiając widoczne powiadomienie i alarm odświeżający pasek postępu.

### Jakość
- `flutter analyze` bez uwag, `flutter test` 92/92.

## 0.7.0+15 — 2026-12-14

### Wydanie podpisane własnym kluczem
- APK jest podpisany **kluczem release** (certyfikat `CN=Czas na Post`), a nie kluczem debug. `tools/release_apk.sh` sprawdza certyfikat przez `apksigner` i **przerywa**, jeśli wykryje klucz debug.
- **Aktualizacja wymaga odinstalowania** aplikacji: podpis jest inny niż w wersjach 0.5.1–0.6.6, więc Android nie pozwoli nadpisać instalacji. Kolejność: eksport JSON → odinstalowanie → instalacja 0.7.0 → import JSON.
- `allowBackup` pozostaje wyłączone, więc odinstalowanie kasuje bazę — bez eksportu dane przepadają.

### Naprawione
- `tools/export_project.sh` nie pakuje już `android/key.properties`, `*.jks`, `*.keystore`, `review/` i `docs/internal/`; wcześniej archiwum przenoszenia zawierało hasło do klucza podpisującego.

### Jakość
- `flutter test` 92/92, `flutter analyze` bez uwag.

## 0.6.6+14 — 2026-12-03

### Dodane
- W **Ustawieniach** pod wyborem języka widnieje informacja, że hindi i niemiecki są tłumaczone eksperymentalnie i mogą zawierać błędy. Komunikat przetłumaczony na cztery języki.

### Jakość
- `flutter test` 91/91.

## 0.6.5+13 — 2026-12-03

### Naprawione
- **Uszkodzony backup daje czytelny komunikat.** Pusty lub powtórzony identyfikator w pliku kończył się surowym błędem SQLite; teraz import odrzuca plik przed zapisem z komunikatem „Plik backupu jest uszkodzony…”. Dodano też limit 200 000 rekordów.
- **Odmowa zgody na powiadomienia nie włącza przełącznika.** Jeśli Android odmówi, ustawienie zostaje wyłączone, a użytkownik widzi wyjaśnienie — zamiast przełącznika „włączone” i ciszy.

### Usunięte
- Nieosiągalny kod onboardingu (~1000 linii ekranów, do których nie prowadziła żadna trasa).
- Nieużywane stałe (`databaseName`, `appName`, cele wody i elektrolitów), dziewięć martwych metod mostka natywnego oraz `resetOnboarding`.

### Jakość
- `flutter test` 91/91 (nowy test walidacji backupu).

## 0.6.4+12 — 2026-12-03

### Naprawione
- **Import backupu zatrzymuje timer postu.** Przed wczytaniem danych kontroler postu jest wstrzymywany, a po zakończeniu wznawiany; wcześniej tick mógł w trakcie importu zapisać post ze starym identyfikatorem i nadpisać świeżo przywrócony rekord.

### Zmienione
- **Baza działa na osobnym wątku** (`NativeDatabase.createInBackground`). Zapytania i import nie blokują już wątku interfejsu, więc długa historia nie powoduje zacięć animacji.

## 0.6.3+11 — 2026-12-03

### Naprawione
- **Cykl nie dopisuje postów, których nie było.** Po dłuższej przerwie w używaniu aplikacji plan nie jest już „doganiany” wpisami z datami wstecz. Zamykany jest tylko post, który naprawdę trwał; jeśli okno jedzenia też minęło, cykl się zatrzymuje, a użytkownik widzi komunikat „Plan zatrzymany po przerwie…”. Nowy post startuje wyłącznie wtedy, gdy granica minęła nie dawniej niż 15 minut (spóźniony alarm).
- **Ręczne „Zakończ post” nie wyłącza pętli na zawsze.** Zatrzymanie cyklu czyści tylko jego stan; ustawienie „zapętlaj szablon” zostaje, więc ponowny wybór tego samego planu znów działa w pętli, bez tworzenia nowego planu.

### Dodane
- 5 testów reguł nadrabiania i zatrzymania cyklu (razem 90).

## 0.6.2+10 — 2026-12-03

### Zmienione
- **Język przy pierwszym uruchomieniu pochodzi z systemu.** Polski telefon → polski, niemiecki → niemiecki, hindi → hindi; każdy inny język → angielski. Wcześniej domyślnie włączał się polski niezależnie od ustawień telefonu.
- Wybór języka w Ustawieniach nadal ma pierwszeństwo i jest zapamiętywany. Dopóki użytkownik nic nie wybierze, aplikacja podąża za językiem systemu przy każdym starcie.
- Treści powiadomień używają tego samego języka co interfejs.

### Jakość
- `flutter test` 83/83 (4 nowe testy wyboru języka).

## 0.6.1+9 — 2026-12-03

### Naprawione
- **Dane z importu są widoczne od razu.** Repozytoria trzymają migawkę w pamięci, a import odświeżał tylko kontrolery — przywrócone posty, wpisy i plany pojawiały się dopiero po restarcie aplikacji. Teraz import przeładowuje wszystkie cztery repozytoria przed odświeżeniem widoków.
- **Numer wersji w Ustawieniach** pochodzi z `AppConstants.appVersion`; było tam wpisane na sztywno `0.5.0`, teraz `0.6.1`.

### Jakość
- `flutter test` 79/79 (nowy test regresyjny na migawkę po imporcie).

## 0.6.0+8 — 2026-12-03

### Zmienione
- **Baza danych przeniesiona z ObjectBox do SQLite (`drift`).** 11 tabel, cztery repozytoria z niezmienionym API, `BackupService` w tym samym formacie JSON (v1).
- Odczyty pozostały synchroniczne (migawka w pamięci odświeżana po zapisie), więc kontrolery i interfejs nie wymagały zmian.
- ObjectBox, jego generator i biblioteka natywna zostały usunięte: brak własnościowych binariów, licencja GPL-3.0 jest teraz spójna z całym APK, a F-Droid nie jest już blokowany licencyjnie.

### Jak przenieść dane z 0.5.x
Ta wersja **nie odczytuje** starej bazy ObjectBox. Przed aktualizacją:
1. W 0.5.x: **Ustawienia → Dane → Eksport** i zapisz plik JSON.
2. Zainstaluj 0.6.0, otwórz **Ustawienia → Dane → Import** i wskaż ten plik.

### Jakość
- `flutter analyze` bez uwag; `flutter test` 78/78.

## 0.5.1+7 — 2026-12-03

### Naprawione
- **Import backupu na świeżej instalacji już nie kończy się błędem.** Importer wstawiał rekordy z identyfikatorami zapisanymi w pliku, a ObjectBox odrzuca jawne ID większe lub równe własnej sekwencji — po wyczyszczeniu bazy sekwencja nie wraca do zera. Teraz rekordy są wstawiane jako nowe (ID nadaje baza), a `uid` pozostają bez zmian. Powiązanie notatek z postem (`NoteEntry.fastId`) jest przepinane na nowe ID. Dotyczyło to przenoszenia danych na nowy telefon.

### Dodane
- `test/data_layer_test.dart` — 23 testy warstwy danych na magazynie w pamięci: repozytoria ObjectBox, statystyki i `resetSettings`, eksport/import backupu, obsługa uszkodzonych plików. Razem **70/70**.
- `tools/fetch_objectbox_lib.sh` — pobiera bibliotekę ObjectBox C 5.3.2 dla testów hostowych z weryfikacją SHA-256; bez niej testy bazy są pomijane z czytelnym komunikatem.
- `LICENSE` — GPL-3.0.
- `docs/TESTING.md` — jak uruchamiać testy i co pokrywają.

## 0.5.0+6 — 2026-11-17

### Zmiany
- Dodano języki **hindi** i **niemiecki**: pełne tłumaczenie interfejsu (334 klucze), nazwy aplikacji i kanały powiadomień, wybór w Ustawieniach jako przewijane chipy.
- **Europa** używa teraz **mg/dL** dla glukozy (ketony pozostają w mmol/L). UK i USA bez zmian.
- Statystyki dziennika mają nowe etykiety: **Liczba postów**, **Najdłuższy pojedynczy post**, **Suma godzin postu**, **Dni w poście**.
- Usunięto zębatkę ustawień z nagłówka **Historii** (ustawienia nadal są w Dzienniku).
- Kafelki statystyk dopasowują wysokość do dwuliniowych etykiet, bez przycinania tekstu.
- Testy: **47/47**; `flutter analyze` bez uwag.


## 0.4.0+5 — 2026-11-11

### Zmiany
- Dodano systemy jednostek: **Europa** (kg, cm, mmol/L), **UK** (lb, in, mmol/L) i **USA** (lb, in, mg/dL).
- Przełączanie jednostek działa teraz w całej aplikacji: waga, wykresy wagi, pomiary ciała, glukoza, ketony, historia dnia i dialogi dodawania.
- Wartości są nadal przechowywane kanonicznie (kg, cm, mg/dL, mmol/L), więc zmiana systemu nie modyfikuje danych i backupów.
- Dodano przełącznik **Ukryj pozostałe plany** — pokazuje tylko aktywny plan, Elastyczne i Szablony.
- Przywrócono pełną szerokość Elastycznego i Szablonów; Elastyczne jest nad Szablonami.
- Potwierdzono domyślną kolejność sekcji Dziennika: Post, Krew, Waga, Więcej wpisów.
- Naprawiono zamykanie dialogów liczbowych i tekstowych (kontrolery nie są już używane po zwolnieniu).

## 0.3.1+4 — 2026-11-07

### Zmiany
- Opcja „Flexi” nazywa się teraz **Elastyczne**, a „Moje szablony” — **Szablony**.
- Elastyczne i Szablony są pokazane jako dwa kafelki obok siebie, w tym samym układzie co pozostałe plany.
- Pomiar ciała jest uporządkowany od góry do dołu: klatka piersiowa, talia, biodra, udo — także w oknie dodawania.
- Usunięto dekoracyjny pasek pod wagą w sekcji Waga (pokazywał tylko pozycję między min/max, bez celu).
- Etykiety dni na wykresach liniowych są wyśrodkowane na równych odstępach; skrajne dni nie są już dosuwane do krawędzi.
- Kafelki planów mają większą wysokość, żeby nie ucinały tekstu przy większej czcionce.
- Potwierdzono: systemowa nazwa aplikacji w nagłówku powiadomienia zależy od języka systemu również na Androidzie 13+ (per-app language nie zmienia etykiety rysowanej przez SystemUI). Treść powiadomienia i kategorie nadal podążają za językiem aplikacji.

## 0.3.0+3 — 2026-11-07

### Poprawki
- Material You korzysta teraz z pełnej palety tonalnej tapety (akcenty i neutralne tła), a nie tylko z jednego koloru przeliczanego przez Flutter. Przycisk i pierścień używają koloru tapety, gdy Material You jest włączony.
- Pętla 1:1 dogania wszystkie pominięte cykle od razu po powrocie do aplikacji; stan nie aktualizuje się już na oczach użytkownika.
- Natywny alarm pętli potrafi nadrobić kilka pominiętych faz (Doze, uśpienie) i od razu pokazuje właściwą fazę.
- Pasek postępu powiadomienia odświeża się w tle co minutę przez usługę oraz co 5 minut przez alarm, nawet gdy usługa zostanie zatrzymana.
- Przywrócono kategorię powiadomień **Fasting phase alerts** (Alerty faz postu) obok **Fasting status**; dźwięki faz korzystają z tej kategorii.
- Dodano pola **klatka piersiowa** i **udo** do pomiarów ciała.
- Język aplikacji jest przekazywany do Androida 13+ (per-app language), więc treść i kategorie powiadomień podążają za językiem aplikacji. Systemowa nazwa aplikacji w nagłówku powiadomienia pozostaje w języku systemu (tak działa SystemUI, również na Androidzie 13+).
- Naprawiono błąd zamykania okna szablonu planu (kontrolery tekstowe używane po zwolnieniu).

## 0.2.0+2 — 2026-11-06

### Zmiany
- Dodano 5 kolorów akcentu dla głównego przycisku pod zegarem i pierścienia postu: bursztyn, turkus, niebieski, róż i zieleń.
- Wybór jest dostępny w Ustawieniach → Wygląd i jest zapisywany.
- Kolor przycisku i gradient pierścienia zmieniają się razem.
- Motyw aplikacji i Material You pozostają niezależne od koloru akcentu.
- Testy: 30/30.

## 0.1.0+1 — 2026-11-06

### Pierwsze wydanie niezależnego projektu
- Nowy, niezależny katalog `~/Projekty/czas-na-post` z własną historią Git.
- Nowy package Android: `com.proboszcz.czasnapost` — osobna instalacja obok starszej wersji.
- Domyślny motyw: **Lucent Orng**, tryb ciemny.
- Nowy pierścień postu: paleta bursztyn → pomarańcz → koral.
- Nowa ikona: zegar w ciepłym pierścieniu (launcher, adaptive, monochrome, powiadomienie).
- Przeniesione funkcje: timer, plany, historia, dziennik, wykresy, powiadomienia, Material You i motywy OpenCode.
- Testy: 29/29.
