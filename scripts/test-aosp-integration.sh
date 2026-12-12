#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/build"
: > "$TMP_DIR/build/envsetup.sh"
KLAY_AOSP_DIR="$TMP_DIR" bash "$ROOT_DIR/scripts/integrate-aosp.sh"

test -s "$TMP_DIR/device/klay/emulator/AndroidProducts.mk"
test -s "$TMP_DIR/device/klay/emulator/klay_x86_64.mk"
grep -q 'klay_x86_64-userdebug' "$TMP_DIR/device/klay/emulator/AndroidProducts.mk"
grep -q 'PRODUCT_BRAND := KLAY' "$TMP_DIR/device/klay/emulator/klay_x86_64.mk"

echo "KLAY AOSP product integration test passed."
