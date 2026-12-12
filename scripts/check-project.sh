#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
python3 -m json.tool "$ROOT_DIR/design/tokens.json" >/dev/null
python3 -m json.tool "$ROOT_DIR/device/registry.json" >/dev/null
python3 "$ROOT_DIR/scripts/validate-device-registry.py"
bash -n "$ROOT_DIR/scripts/bootstrap-aosp.sh"
bash -n "$ROOT_DIR/scripts/build-aosp.sh"
bash -n "$ROOT_DIR/scripts/integrate-aosp.sh"
bash -n "$ROOT_DIR/scripts/test-aosp-integration.sh"
bash "$ROOT_DIR/scripts/test-aosp-integration.sh"
test -s "$ROOT_DIR/README.md"
test -s "$ROOT_DIR/docs/PRODUCT_VISION.md"
test -s "$ROOT_DIR/docs/DEVICE_REQUIREMENTS.md"
test -s "$ROOT_DIR/device/klay/emulator/AndroidProducts.mk"
test -s "$ROOT_DIR/device/klay/emulator/klay_x86_64.mk"
test -s "$ROOT_DIR/apps/klay-launcher/settings.gradle.kts"
test -s "$ROOT_DIR/apps/klay-launcher/app/build.gradle.kts"
test -s "$ROOT_DIR/apps/klay-launcher/app/src/main/AndroidManifest.xml"
test -s "$ROOT_DIR/apps/klay-launcher/app/src/main/java/com/klay/launcher/MainActivity.kt"
echo "KLAY OS repository checks passed."
