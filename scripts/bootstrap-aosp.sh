#!/usr/bin/env bash
set -Eeuo pipefail

# KLAY OS AOSP workspace bootstrap.
# This downloads the upstream AOSP source; it does not create a phone ROM.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"
AOSP_TAG="${KLAY_AOSP_TAG:-android-15.0.0_r1}"
JOBS="${JOBS:-$(nproc)}"

bash "$ROOT_DIR/scripts/check-build-host.sh"\n\nif [[ "$(uname -s)" != "Linux" ]]; then
  echo "KLAY OS AOSP builds require a supported 64-bit Linux host." >&2
  exit 1
fi

for cmd in git curl python3; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing required command: $cmd" >&2
    exit 1
  }
done

mkdir -p "$WORKSPACE/bin"
if ! command -v repo >/dev/null 2>&1; then
  curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$WORKSPACE/bin/repo"
  chmod +x "$WORKSPACE/bin/repo"
  export PATH="$WORKSPACE/bin:$PATH"
fi

if [[ ! -d "$WORKSPACE/.repo" ]]; then
  mkdir -p "$WORKSPACE"
  cd "$WORKSPACE"
  repo init -u https://android.googlesource.com/platform/manifest -b "$AOSP_TAG"
else
  echo "AOSP workspace already initialized at $WORKSPACE"
fi

cd "$WORKSPACE"
repo sync -c -j"$JOBS" --force-sync
printf '\nAOSP source synced. Workspace: %s\n' "$WORKSPACE"
printf 'Next: run scripts/build-aosp.sh after installing the host packages required by the selected AOSP release.\n'
