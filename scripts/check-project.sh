#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
python3 -m json.tool "$ROOT_DIR/design/tokens.json" >/dev/null
python3 -m json.tool "$ROOT_DIR/device/registry.json" >/dev/null
python3 "$ROOT_DIR/scripts/validate-device-registry.py"
python3 "$ROOT_DIR/scripts/validate-overlays.py"
bash -n "$ROOT_DIR/scripts/check-build-host.sh"\nbash -n "$ROOT_DIR/scripts/bootstrap-aosp.sh"
bash -n "$ROOT_DIR/scripts/build-aosp.sh"
bash -n "$ROOT_DIR/scripts/run-emulator.sh"
bash -n "$ROOT_DIR/scripts/integrate-aosp.sh"
bash -n "$ROOT_DIR/scripts/test-aosp-integration.sh"
bash "$ROOT_DIR/scripts/test-aosp-integration.sh"
test -s "$ROOT_DIR/README.md"
test -s "$ROOT_DIR/docs/PRODUCT_VISION.md"
test -s "$ROOT_DIR/docs/DEVICE_REQUIREMENTS.md"
test -s "$ROOT_DIR/design/INTERFACE_SPEC.md"
test -s "$ROOT_DIR/device/klay/emulator/AndroidProducts.mk"
test -s "$ROOT_DIR/device/klay/emulator/klay_x86_64.mk"
test -s "$ROOT_DIR/device/klay/emulator/overlay/packages/apps/Settings/res/values/colors.xml"
test -s "$ROOT_DIR/device/template/README.md"
test -s "$ROOT_DIR/device/template/AndroidProducts.mk.example"
test -s "$ROOT_DIR/device/template/device.mk.example"
test -s "$ROOT_DIR/device/template/BoardConfig.mk.example"
python3 -m json.tool "$ROOT_DIR/device/template/device-entry.json.example" >/dev/null
test -s "$ROOT_DIR/scripts/run-emulator.sh"\ntest -s "$ROOT_DIR/scripts/check-build-host.sh"
echo "KLAY OS repository checks passed."
