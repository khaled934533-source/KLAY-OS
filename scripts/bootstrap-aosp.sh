#!/usr/bin/env bash
set -Eeuo pipefail

# KLAY OS AOSP workspace bootstrap.
# This downloads the upstream AOSP source; it does not create a phone ROM.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"
AOSP_TAG="${KLAY_AOSP_TAG:-android-15.0.0_r1}"
JOBS="${JOBS:-$(nproc)}"

bash "$ROOT_DIR/scripts/check-build-host.sh"

if [[ "$(uname -s)" != "Linux" ]]; then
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

mkdir -p "$WORKSPACE"
cd "$WORKSPACE"
MARKER="$WORKSPACE/.klay-aosp-tag"
if [[ -d "$WORKSPACE/.repo" ]]; then
  if [[ -f "$MARKER" && "$(cat "$MARKER")" != "$AOSP_TAG" ]]; then
    echo "AOSP workspace is pinned to $(cat "$MARKER"), but KLAY requests $AOSP_TAG." >&2
    echo "Use a separate KLAY_AOSP_DIR for another baseline; do not silently mix source revisions." >&2
    exit 1
  fi
  if [[ ! -f "$MARKER" ]]; then
    echo "Existing AOSP workspace has no KLAY baseline marker; reinitializing manifest to $AOSP_TAG."
    repo init -u https://android.googlesource.com/platform/manifest -b "$AOSP_TAG"
  else
    echo "AOSP workspace already initialized at $WORKSPACE for $AOSP_TAG"
  fi
else
  repo init -u https://android.googlesource.com/platform/manifest -b "$AOSP_TAG"
fi

printf '%s\\n' "$AOSP_TAG" > "$MARKER"
repo sync -c -j"$JOBS" --force-sync
printf '\nAOSP source synced. Workspace: %s\n' "$WORKSPACE"
printf 'Next: run scripts/build-aosp.sh after installing the host packages required by the selected AOSP release.\n'
