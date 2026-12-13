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
test -s "$PRODUCT_DIR/overlay/packages/SystemUI/res/values/colors.xml"
test -s "$PRODUCT_DIR/overlay/packages/apps/Launcher3/res/values/colors.xml"
test -s "$PRODUCT_DIR/overlay/packages/apps/Settings/res/values/colors.xml"
grep -q 'klay_x86_64-userdebug' "$PRODUCT_DIR/AndroidProducts.mk"
grep -q 'PRODUCT_BRAND := KLAY' "$PRODUCT_DIR/klay_x86_64.mk"
grep -q 'PRODUCT_PACKAGE_OVERLAYS += device/klay/emulator/overlay' "$PRODUCT_DIR/klay_x86_64.mk"

python3 - "$PRODUCT_DIR/overlay/frameworks/base/core/res/res/values/config.xml" "$PRODUCT_DIR/overlay/packages/SystemUI/res/values/colors.xml" "$PRODUCT_DIR/overlay/packages/apps/Launcher3/res/values/colors.xml" "$PRODUCT_DIR/overlay/packages/apps/Settings/res/values/colors.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET

framework = ET.parse(sys.argv[1]).getroot()
framework_resources = {node.attrib.get("name"): (node.text or "").strip() for node in framework}
assert framework_resources.get("config_defaultNightMode") == "2", framework_resources
assert framework_resources.get("config_lockDayNightMode") == "false", framework_resources

systemui = ET.parse(sys.argv[2]).getroot()
systemui_colors = {node.attrib.get("name"): (node.text or "").strip() for node in systemui}
assert systemui_colors.get("system_bar_background_opaque") == "#FF050505", systemui_colors
assert systemui_colors.get("status_bar_clock_color") == "#FFFFFFFF", systemui_colors
assert systemui_colors.get("qs_text") == "#FFFFFFFF", systemui_colors
assert systemui_colors.get("qs_subhead") == "#99FFFFFF", systemui_colors
assert systemui_colors.get("keyguard_affordance") == "#FFFFFFFF", systemui_colors
assert systemui_colors.get("notification_shade_background_color") == "#FF080808", systemui_colors
assert systemui_colors.get("notification_material_background_dark_color") == "#FF242424", systemui_colors
assert systemui_colors.get("navigation_bar_icon_color") == "#E5FFFFFF", systemui_colors
assert systemui_colors.get("recents_task_view_default_background_color") == "#FF202020", systemui_colors

launcher = ET.parse(sys.argv[3]).getroot()
launcher_colors = {node.attrib.get("name"): (node.text or "").strip() for node in launcher}
assert launcher_colors.get("folder_background_dark") == "#171717", launcher_colors
assert launcher_colors.get("folder_text_color_dark") == "#FFFFFFFF", launcher_colors
assert launcher_colors.get("popup_color_primary_dark") == "#151515", launcher_colors
assert launcher_colors.get("pagination_indicator_dot_color_dark") == "#FFFFFFFF", launcher_colors
settings = ET.parse(sys.argv[4]).getroot()
settings_colors = {node.attrib.get("name"): (node.text or "").strip() for node in settings}
assert settings_colors.get("icon_accent") == "#FFFFFFFF", settings_colors
assert settings_colors.get("homepage_network_background") == "#252525", settings_colors
assert settings_colors.get("search_bar_background") == "#1C1C1C", settings_colors
assert settings_colors.get("message_bubble_outgoing") == "#E5E5E5", settings_colors
PY

echo "KLAY native framework, SystemUI, Launcher3, and Settings overlay integration tests passed."
