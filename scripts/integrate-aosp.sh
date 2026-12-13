#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="${KLAY_AOSP_DIR:-$ROOT_DIR/.aosp}"
SOURCE_PRODUCT="$ROOT_DIR/device/klay/emulator"
DEST_PRODUCT="$WORKSPACE/device/klay/emulator"

if [[ ! -f "$WORKSPACE/build/envsetup.sh" ]]; then
  echo "AOSP source not found at $WORKSPACE. Run scripts/bootstrap-aosp.sh first." >&2
  exit 1
fi

if [[ ! -f "$SOURCE_PRODUCT/AndroidProducts.mk" || ! -f "$SOURCE_PRODUCT/klay_x86_64.mk" ]]; then
  echo "KLAY AOSP product definition is incomplete." >&2
  exit 1
fi

mkdir -p "$DEST_PRODUCT"
cp -a "$SOURCE_PRODUCT/." "$DEST_PRODUCT/"
mkdir -p "$DEST_PRODUCT/bootanimation"
python3 "$ROOT_DIR/scripts/generate-bootanimation.py" --output "$DEST_PRODUCT/bootanimation/bootanimation.zip"
WALLPAPER="$DEST_PRODUCT/overlay/frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png"
python3 "$ROOT_DIR/scripts/generate-wallpaper.py" --output "$WALLPAPER"

echo "Integrated KLAY product into AOSP source:"
echo "  $DEST_PRODUCT"
echo "Lunch target: klay_x86_64-userdebug"
