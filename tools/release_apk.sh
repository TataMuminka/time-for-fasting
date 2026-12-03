#!/usr/bin/env bash
# Build the release APK for the current pubspec version and copy it to ~/Pobrane.
#
# Releases are always a single universal APK: it installs on every supported
# ABI (arm64-v8a, armeabi-v7a, x86, x86_64) and keeps one file, one checksum and
# one download link. Per-ABI splits are deliberately not supported.
#
# Usage: tools/release_apk.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=tools/env.sh
. "${ROOT}/tools/env.sh"

VERSION="$(awk '/^version:/ {print $2}' "$ROOT/pubspec.yaml" | cut -d+ -f1)"
BUILD="$(awk '/^version:/ {print $2}' "$ROOT/pubspec.yaml" | cut -d+ -f2)"
OUT="$HOME/Pobrane"
ARCHIVE="$HOME/Projekty/Czas-na-Post-APK"
APP_NAME="Czas-na-Post"
mkdir -p "$OUT" "$ARCHIVE"

cd "$ROOT"
echo "== Czas na Post $VERSION+$BUILD (universal) =="

flutter build apk --release

APK="$ROOT/build/app/outputs/flutter-apk/app-release.apk"
TARGET="$OUT/${APP_NAME}-${VERSION}-universal.apk"

cp "$APK" "$TARGET"
cp "$TARGET" "$ARCHIVE/${APP_NAME}-${VERSION}-universal.apk"
ln -sfn "$ARCHIVE/${APP_NAME}-${VERSION}-universal.apk" \
  "$ARCHIVE/${APP_NAME}-latest-universal.apk"

ls -lh "$TARGET"
echo
echo "== SHA-256 =="
sha256sum "$TARGET"
echo
echo "Instalacja: adb install -r $TARGET"
