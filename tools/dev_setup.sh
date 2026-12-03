#!/usr/bin/env bash
# Czas na Post — local development bootstrap.
# Usage: tools/dev_setup.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=tools/env.sh
. "${ROOT}/tools/env.sh"

cd "$ROOT"

echo "== Flutter =="
flutter --version

echo "== Dependencies =="
flutter pub get

echo "== drift codegen =="
dart run build_runner build

echo "== Analyze =="
flutter analyze

echo "== Tests =="
flutter test

echo
echo "Gotowe. Uruchom: flutter run"
echo "Build APK:      flutter build apk --debug"
