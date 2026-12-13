#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/build"
: > "$TMP_DIR/build/envsetup.sh"
KLAY_AOSP_DIR="$TMP_DIR" bash "$ROOT_DIR/scripts/integrate-aosp.sh"

PRODUCT_DIR="$TMP_DIR/device/klay/emulator"
test -s "$PRODUCT_DIR/AndroidProducts.mk"
test -s "$PRODUCT_DIR/klay_x86_64.mk"
test -s "$PRODUCT_DIR/overlay/frameworks/base/core/res/res/values/config.xml"
grep -q 'klay_x86_64-userdebug' "$PRODUCT_DIR/AndroidProducts.mk"
grep -q 'PRODUCT_BRAND := KLAY' "$PRODUCT_DIR/klay_x86_64.mk"
grep -q 'PRODUCT_PACKAGE_OVERLAYS += device/klay/emulator/overlay' "$PRODUCT_DIR/klay_x86_64.mk"

python3 - "$PRODUCT_DIR/overlay/frameworks/base/core/res/res/values/config.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
resources = {node.attrib.get("name"): (node.text or "").strip() for node in root}
assert resources.get("config_defaultNightMode") == "2", resources
assert resources.get("config_lockDayNightMode") == "false", resources
PY

echo "KLAY native framework overlay integration test passed."
