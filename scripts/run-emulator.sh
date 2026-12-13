#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"
PRODUCT_OUT="$WORKSPACE/out/target/product/generic_x86_64"
SYSTEM_IMAGE="$PRODUCT_OUT/system.img"

if [[ ! -f "$SYSTEM_IMAGE" ]]; then
  echo "KLAY OS system image not found: $SYSTEM_IMAGE" >&2
  echo "Build it first with: bash scripts/build-aosp.sh" >&2
  exit 1
fi

if ! command -v emulator >/dev/null 2>&1; then
  echo "Android Emulator executable was not found in PATH." >&2
  echo "Install Android Emulator and add its emulator/ directory to PATH." >&2
  exit 1
fi

echo "Launching the KLAY OS x86_64 emulator image..."
exec emulator -sysdir "$PRODUCT_OUT" -writable-system -no-snapshot -show-kernel "$@"
