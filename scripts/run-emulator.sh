#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"
PRODUCT_OUT="$WORKSPACE/out/target/product/generic_x86_64"
SYSTEM_IMAGE="$PRODUCT_OUT/system.img"
AOSP_EMULATOR="$WORKSPACE/out/host/linux-x86/bin/emulator"
EMULATOR="${KLAY_EMULATOR:-}"

if [[ ! -f "$SYSTEM_IMAGE" ]]; then
  echo "KLAY OS system image not found: $SYSTEM_IMAGE" >&2
  echo "Build it first with: bash scripts/build-aosp.sh" >&2
  exit 1
fi

if [[ -z "$EMULATOR" ]]; then
  if [[ -x "$AOSP_EMULATOR" ]]; then
    EMULATOR="$AOSP_EMULATOR"
  elif command -v emulator >/dev/null 2>&1; then
    EMULATOR="$(command -v emulator)"
  else
    echo "Android Emulator executable was not found." >&2
    echo "Build AOSP's emulator target or install Android Emulator and set KLAY_EMULATOR." >&2
    exit 1
  fi
fi

if [[ ! -x "$EMULATOR" ]]; then
  echo "Configured emulator is not executable: $EMULATOR" >&2
  exit 1
fi

echo "Launching KLAY OS x86_64 product from: $PRODUCT_OUT"
exec "$EMULATOR" -sysdir "$PRODUCT_OUT" -writable-system -no-snapshot -show-kernel "$@"
