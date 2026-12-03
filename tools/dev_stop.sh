#!/usr/bin/env bash
# Czas na Post — zwalnia RAM po pracy: Gradle, Kotlin daemon i emulator.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "== Gradle =="
if [ -x "$ROOT/android/gradlew" ]; then
  (cd "$ROOT/android" && ./gradlew --stop) || true
fi

echo "== Kotlin daemon =="
pkill -f '[K]otlinCompileDaemon' 2>/dev/null || true

echo "== Emulator =="
if command -v adb >/dev/null 2>&1; then
  adb emu kill 2>/dev/null || true
fi

echo "== RAM =="
free -h
