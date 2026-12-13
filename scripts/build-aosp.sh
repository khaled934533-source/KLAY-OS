#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"
TARGET="${KLAY_BUILD_TARGET:-klay_x86_64-userdebug}"
EXPECTED_TAG="${KLAY_AOSP_TAG:-android-15.0.0_r1}"
BASELINE_MARKER="$WORKSPACE/.klay-aosp-tag"
CPU_COUNT="$(nproc)"

# Limit parallel compilation according to available memory to reduce OOM failures.
if [[ -z "${JOBS:-}" ]]; then
  RAM_KB="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
  RAM_GB="$((RAM_KB / 1024 / 1024))"
  JOBS="$((RAM_GB / 6))"
  (( JOBS < 1 )) && JOBS=1
  (( JOBS > CPU_COUNT )) && JOBS="$CPU_COUNT"
fi

bash "$ROOT_DIR/scripts/check-build-host.sh"

if [[ ! -f "$WORKSPACE/build/envsetup.sh" ]]; then
  echo "AOSP source not found. Run scripts/bootstrap-aosp.sh first." >&2
  exit 1
fi

if [[ ! -f "$BASELINE_MARKER" ]]; then
  echo "AOSP baseline marker is missing. Run scripts/bootstrap-aosp.sh first." >&2
  exit 1
fi
if [[ "$(cat "$BASELINE_MARKER")" != "$EXPECTED_TAG" ]]; then
  echo "AOSP workspace baseline does not match requested tag $EXPECTED_TAG." >&2
  exit 1
fi

bash "$ROOT_DIR/scripts/integrate-aosp.sh"

cd "$WORKSPACE"
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "$TARGET"
echo "Building with $JOBS parallel jobs (CPU threads: $CPU_COUNT)."
m -j"$JOBS"

echo
echo "AOSP build completed for target: $TARGET"
echo "This is the KLAY x86_64 emulator product, not a flashable image for a physical phone."
echo "Build output is under: $WORKSPACE/out/"
