#!/usr/bin/env bash
# Tworzy przenośne archiwum projektu: źródła, assety, dokumentacja, historia git
# i wszystkie niecommitowane zmiany. Nie zawiera artefaktów build/ ani ścieżek
# lokalnych (android/local.properties).
# Usage: tools/export_project.sh [output.tar.gz]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME="$(basename "$ROOT")"
VERSION="$(awk '/^version:/ {print $2}' "$ROOT/pubspec.yaml")"
DATE="$(date +%Y-%m-%d)"
OUT="${1:-$HOME/Projekty/${NAME}-transfer-${VERSION//+/_}-${DATE}.tar.gz}"
PARENT="$(dirname "$ROOT")"

echo "== Projekt =="
echo "Ścieżka: $ROOT"
echo "Wersja:   $VERSION"
if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  echo "Commit:   $(git -C "$ROOT" rev-parse --short HEAD) (gałąź: $(git -C "$ROOT" branch --show-current))"
  CHANGES="$(git -C "$ROOT" status --porcelain --untracked-files=no | wc -l)"
  UNTRACKED="$(git -C "$ROOT" status --porcelain | grep -c '^??' || true)"
  echo "Zmiany w plikach śledzonych: $CHANGES"
  echo "Pliki untracked: $UNTRACKED"
  if [ "$CHANGES" -gt 0 ]; then
    echo "UWAGA: archiwum zawiera niecommitowane zmiany (to zamierzone)."
  fi
fi

if [ -e "$OUT" ]; then
  echo "BŁĄD: plik docelowy już istnieje: $OUT" >&2
  echo "Podaj inną nazwę: tools/export_project.sh /ścieżka/nowe-archiwum.tar.gz" >&2
  exit 1
fi

mkdir -p "$(dirname "$OUT")"

tar \
  --exclude="$NAME/build" \
  --exclude="$NAME/.dart_tool" \
  --exclude="$NAME/.idea" \
  --exclude="$NAME/coverage" \
  --exclude="$NAME/android/.gradle" \
  --exclude="$NAME/android/.cxx" \
  --exclude="$NAME/android/app/.cxx" \
  --exclude="$NAME/android/local.properties" \
  --exclude="$NAME/android/key.properties" \
  --exclude='*.jks' \
  --exclude='*.keystore' \
  --exclude="$NAME/review" \
  --exclude="$NAME/docs/internal" \
  --exclude="$NAME/.trash" \
  --exclude="$NAME/.flutter-plugins-dependencies" \
  --exclude='*.log' \
  -czf "$OUT" \
  -C "$PARENT" "$NAME"

tar -tzf "$OUT" >/dev/null

echo
echo "Archiwum: $OUT"
ls -lh "$OUT" | awk '{print $5, $9}'
echo
echo "SHA-256:"
sha256sum "$OUT"
echo
echo "Przenoszenie: docs/MOVING.md"
