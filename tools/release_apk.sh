#!/usr/bin/env bash
# Build the release APK for the current pubspec version and copy it to ~/Pobrane.
#
# Releases are always a single universal APK: it installs on every supported
# ABI (arm64-v8a, armeabi-v7a, x86, x86_64) and keeps one file, one checksum and
# one download link. Per-ABI splits are deliberately not supported.
#
# Usage: tools/release_apk.sh [--allow-debug-key]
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

# A release signed with the debug key cannot replace an existing install and
# would have to be uninstalled first, taking the database with it.
APKSIGNER="$(ls -d "${ANDROID_HOME}"/build-tools/*/apksigner 2>/dev/null | sort -V | tail -1)"
if [ -z "${APKSIGNER}" ]; then
  echo "BŁĄD: nie znaleziono apksigner w ${ANDROID_HOME}/build-tools" >&2
  exit 1
fi
SIGN_INFO="$("${APKSIGNER}" verify --print-certs "${APK}" 2>/dev/null || true)"
CERT_DN="$(printf '%s\n' "${SIGN_INFO}" | grep -m1 'certificate DN' || true)"
if [ -z "${CERT_DN}" ]; then
  echo "BŁĄD: nie udało się odczytać certyfikatu APK." >&2
  exit 1
fi
echo "${CERT_DN}"
case "${CERT_DN}" in
  *"CN=Android Debug"*)
    echo "BŁĄD: APK jest podpisany kluczem debug." >&2
    echo "Utwórz android/key.properties (tools/gen_keystore.sh) albo użyj --allow-debug-key." >&2
    if [ "${1:-}" != "--allow-debug-key" ]; then
      exit 1
    fi
    ;;
esac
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
