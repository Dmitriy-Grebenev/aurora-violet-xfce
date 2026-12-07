#!/usr/bin/env bash
# Build a portable Aurora Violet theme archive.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${1:-$ROOT/dist}"
NAME="aurora-violet-theme-$(date +%Y%m%d)"

mkdir -p "$OUT"
cd "$ROOT"

tar --exclude='./.git' \
    --exclude='./dist' \
    --exclude='./backup-*' \
    --exclude='./panel-*.png' \
    --exclude='./font-preview*.png' \
    --exclude='./fonts' \
    --exclude='./themes' \
    -czf "$OUT/$NAME.tar.gz" .

sha256sum "$OUT/$NAME.tar.gz" > "$OUT/$NAME.tar.gz.sha256"
ls -lh "$OUT/$NAME.tar.gz" "$OUT/$NAME.tar.gz.sha256"
echo "Готово: $OUT/$NAME.tar.gz"
