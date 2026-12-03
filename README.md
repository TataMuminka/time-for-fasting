# Time for Fasting · Czas na Post

**An offline fasting journal for Android.** No account, no cloud, no analytics —
your fasting history stays on your phone.

<img src="docs/screenshots/dashboard.png" width="260" alt="Dashboard"> <img src="docs/screenshots/plans.png" width="260" alt="Fasting plans"> <img src="docs/screenshots/journal.png" width="260" alt="Journal">

## What it does

- **One tap to start and stop a fast**, with an editable start and end time down to the minute.
- **19 fasting plans** in four groups (short 11:13–15:9, medium 16:8–19:5, advanced 20:4–23:1, long 24–72 h) plus **Flexible** with any start and end, up to 999 h.
- **Your own templates** that can loop: fast → eating window → next fast, restored after a restart.
- **Day history**: swipeable week, calendar, one progress bar, and sections for fasts, blood, weight and notes.
- **Journal**: statistics (fasts, longest fast, total hours, days fasting) and charts for fasts, blood glucose/ketones and weight, over a week, month, year or all time.
- **Themes**: five colour schemes in light and dark, Material You support, Polish / English / Hindi / German interface.
- **Backup**: export everything to a JSON file and import it on another phone.

Everything works without a network connection: the release build does not even
request the `INTERNET` permission.

## Install

Download the APK from [Releases](../../releases/latest), or build it yourself.
Android 12L (API 32) or newer is required.

```bash
adb install -r Czas-na-Post-<version>-universal.apk
```

## Build from source

Requirements: Flutter 3.47.9 (Dart 3.13.7), JDK 17 or 21, Android SDK 36 with
build-tools 36.

```bash
flutter pub get
dart run build_runner build        # drift code generation
flutter analyze
flutter test
flutter build apk --release        # one universal APK for all ABIs
```

The release is signed with a debug key unless `android/key.properties` points to
your own keystore; [`tools/gen_keystore.sh`](tools/gen_keystore.sh) creates one.
Details in [`docs/RELEASING.md`](docs/RELEASING.md).

## Data and privacy

- Data lives in a local SQLite database (`czas_na_post.sqlite`); the app has no
  network layer, no accounts and no telemetry.
- `Ustawienia → Dane / Settings → Data` exports and imports a versioned JSON backup.
- Uninstalling the app removes its data, so export a backup first.

## Languages

Polish, English, Hindi and German. On the first launch the interface follows the
system language and falls back to English; a language picked in the settings is
remembered.

> **Note:** Polish and English are the primary languages. The Hindi and German
> translations are newer and **experimental** — wording, plurals or layouts may
> still be wrong in places. Corrections and reports are welcome.

## Project status

Version 0.6.6 — `flutter analyze` clean, 91 tests passing, CI runs both on every
push. See [`CHANGELOG.md`](CHANGELOG.md) for history and
[`docs/ROADMAP.md`](docs/ROADMAP.md) for what comes next.

## Documentation

| File | Contents |
|---|---|
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Layers, dependency injection, database, routing |
| [`docs/PARITY.md`](docs/PARITY.md) | Feature matrix and status |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Priorities and next steps |
| [`docs/TESTING.md`](docs/TESTING.md) | How to run the tests and what they cover |
| [`docs/RELEASING.md`](docs/RELEASING.md) | Signing key, release process, what never to publish |
| [`docs/MOVING.md`](docs/MOVING.md) | Moving the project to another machine |
| [`docs/SECURITY-VERIFICATION.md`](docs/SECURITY-VERIFICATION.md) | Toolchain verification notes |
| [`README.pl.md`](README.pl.md) | Wersja polska |

## Licence

Application code: **GPL-3.0** — see [`LICENSE`](LICENSE).

Database: SQLite through [`drift`](https://pub.dev/packages/drift) (Apache-2.0)
and [`sqlite3`](https://pub.dev/packages/sqlite3) (public domain, compiled from
source). No proprietary binaries are shipped, and the GPL-3.0 licence covers the
whole APK.

The app is not a medical device and does not provide medical advice.
