#!/usr/bin/env bash
# Build a release APK for the current pubspec version and copy it to ~/Pobrane.
# By default one universal APK is produced. Use --split only when explicitly
# requested for ABI-specific testing.
# Usage: tools/release_apk.sh [--split]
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
echo "== Czas na Post $VERSION+$BUILD =="

if [ "${1:-}" = "--split" ]; then
  flutter build apk --release --split-per-abi -P force-version-code-ignoring-abi=true
  cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk \
    "$OUT/${APP_NAME}-${VERSION}-arm64.apk"
  cp build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk \
    "$OUT/${APP_NAME}-${VERSION}-armeabi-v7a.apk"
  cp "$OUT/${APP_NAME}-${VERSION}-arm64.apk" "$ARCHIVE/${APP_NAME}-${VERSION}-arm64.apk"
  cp "$OUT/${APP_NAME}-${VERSION}-armeabi-v7a.apk" "$ARCHIVE/${APP_NAME}-${VERSION}-armeabi-v7a.apk"
  ln -sfn "$ARCHIVE/${APP_NAME}-${VERSION}-arm64.apk" "$ARCHIVE/${APP_NAME}-latest-arm64.apk"
  ls -lh "$OUT/${APP_NAME}-${VERSION}-arm64.apk" "$OUT/${APP_NAME}-${VERSION}-armeabi-v7a.apk"
  INSTALL_FILE="$OUT/${APP_NAME}-${VERSION}-arm64.apk"
else
  flutter build apk --release
  cp build/app/outputs/flutter-apk/app-release.apk \
    "$OUT/${APP_NAME}-${VERSION}-universal.apk"
  cp "$OUT/${APP_NAME}-${VERSION}-universal.apk" \
    "$ARCHIVE/${APP_NAME}-${VERSION}-universal.apk"
  ln -sfn "$ARCHIVE/${APP_NAME}-${VERSION}-universal.apk" "$ARCHIVE/${APP_NAME}-latest-universal.apk"
  ls -lh "$OUT/${APP_NAME}-${VERSION}-universal.apk"
  INSTALL_FILE="$OUT/${APP_NAME}-${VERSION}-universal.apk"
fi

echo
echo "== SHA-256 =="
sha256sum "$INSTALL_FILE"
echo
echo "Instalacja: adb install -r $INSTALL_FILE"
