#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
python3 -m json.tool "$ROOT_DIR/design/tokens.json" >/dev/null
bash -n "$ROOT_DIR/scripts/bootstrap-aosp.sh"
bash -n "$ROOT_DIR/scripts/build-aosp.sh"
test -s "$ROOT_DIR/README.md"
test -s "$ROOT_DIR/docs/PRODUCT_VISION.md"
test -s "$ROOT_DIR/docs/DEVICE_REQUIREMENTS.md"
echo "KLAY OS repository checks passed."
