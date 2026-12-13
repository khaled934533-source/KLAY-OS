#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"
TARGET="${KLAY_BUILD_TARGET:-klay_x86_64-userdebug}"
JOBS="${JOBS:-$(nproc)}"

bash "$ROOT_DIR/scripts/check-build-host.sh"\n\nif [[ ! -f "$WORKSPACE/build/envsetup.sh" ]]; then
  echo "AOSP source not found. Run scripts/bootstrap-aosp.sh first." >&2
  exit 1
fi

bash "$ROOT_DIR/scripts/integrate-aosp.sh"

cd "$WORKSPACE"
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "$TARGET"
m -j"$JOBS"

echo
echo "AOSP build completed for target: $TARGET"
echo "This is the KLAY x86_64 emulator product, not a flashable image for a physical phone."
echo "Build output is under: $WORKSPACE/out/"
