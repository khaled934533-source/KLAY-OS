#!/usr/bin/env bash
set -Eeuo pipefail

# Informational host readiness check for a full AOSP source build.
# Thresholds are warnings by default; set KLAY_STRICT_BUILD_HOST=1 to fail.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"
MIN_DISK_GB="${KLAY_MIN_DISK_GB:-400}"
MIN_RAM_GB="${KLAY_MIN_RAM_GB:-64}"
STRICT="${KLAY_STRICT_BUILD_HOST:-0}"
WARNINGS=0

fail_or_warn() {
  local message="$1"
  if [[ "$STRICT" == "1" ]]; then
    echo "ERROR: $message" >&2
    exit 1
  fi
  echo "WARNING: $message" >&2
  WARNINGS=$((WARNINGS + 1))
}

if [[ "$(uname -s)" != "Linux" ]]; then
  fail_or_warn "AOSP platform builds require a supported 64-bit Linux host."
fi
if [[ "$(getconf LONG_BIT 2>/dev/null || echo 0)" != "64" ]]; then
  fail_or_warn "A 64-bit userspace is required."
fi

for cmd in git curl python3 make gcc g++ file zip unzip rsync bc lz4; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    fail_or_warn "Missing host command: $cmd"
  fi
done

if command -v nproc >/dev/null 2>&1; then
  CORES="$(nproc)"
  echo "CPU threads: $CORES"
else
  echo "CPU threads: unknown"
fi

if [[ -r /proc/meminfo ]]; then
  RAM_KB="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
  RAM_GB="$((RAM_KB / 1024 / 1024))"
  echo "Available physical RAM: approximately ${RAM_GB} GiB"
  if (( RAM_GB < MIN_RAM_GB )); then
    fail_or_warn "AOSP build host has ${RAM_GB} GiB RAM; target recommendation is at least ${MIN_RAM_GB} GiB."
  fi
else
  fail_or_warn "Cannot determine physical RAM from /proc/meminfo."
fi

mkdir -p "$WORKSPACE"
DISK_KB="$(df -Pk "$WORKSPACE" | awk 'NR==2 {print $4}')"
DISK_GB="$((DISK_KB / 1024 / 1024))"
echo "Free disk space for workspace: approximately ${DISK_GB} GiB"
if (( DISK_GB < MIN_DISK_GB )); then
  fail_or_warn "Only ${DISK_GB} GiB free; target recommendation is at least ${MIN_DISK_GB} GiB for source plus build output."
fi

if (( WARNINGS == 0 )); then
  echo "Build-host preflight passed the configured thresholds."
else
  echo "Build-host preflight completed with $WARNINGS warning(s)."
fi
