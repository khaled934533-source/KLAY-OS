#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/build"
: > "$TMP_DIR/build/envsetup.sh"
KLAY_AOSP_DIR="$TMP_DIR" bash "$ROOT_DIR/scripts/integrate-aosp.sh"

BOOTANIMATION="$TMP_DIR/device/klay/emulator/bootanimation/bootanimation.zip"
test -s "$BOOTANIMATION"
unzip -t "$BOOTANIMATION" >/dev/null
FRAME_COUNT="$(unzip -Z1 "$BOOTANIMATION" | grep -c '^part0/')"
test "$FRAME_COUNT" -eq 24
test "$(unzip -p "$BOOTANIMATION" desc.txt | sed -n '1p')" = "480 960 24"

WALLPAPER="$TMP_DIR/device/klay/emulator/overlay/frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png"
test -s "$WALLPAPER"
file "$WALLPAPER" | grep -q "PNG image data, 1080 x 2400"

PRODUCT_DIR="$TMP_DIR/device/klay/emulator"
test -s "$PRODUCT_DIR/AndroidProducts.mk"
test -s "$PRODUCT_DIR/klay_x86_64.mk"
test -s "$PRODUCT_DIR/overlay/frameworks/base/core/res/res/values/config.xml"
test -s "$PRODUCT_DIR/overlay/packages/SystemUI/res/values/colors.xml"
test -s "$PRODUCT_DIR/overlay/packages/SystemUI/res/values/config.xml"
test -s "$PRODUCT_DIR/overlay/packages/SystemUI/res-keyguard/values/colors.xml"
test -s "$PRODUCT_DIR/overlay/packages/apps/Launcher3/res/values/colors.xml"
test -s "$PRODUCT_DIR/overlay/packages/apps/Settings/res/values/colors.xml"
grep -q 'klay_x86_64-userdebug' "$PRODUCT_DIR/AndroidProducts.mk"
grep -q 'PRODUCT_BRAND := KLAY' "$PRODUCT_DIR/klay_x86_64.mk"
grep -q 'PRODUCT_PACKAGE_OVERLAYS += device/klay/emulator/overlay' "$PRODUCT_DIR/klay_x86_64.mk"

python3 - "$PRODUCT_DIR/overlay/frameworks/base/core/res/res/values/config.xml" "$PRODUCT_DIR/overlay/packages/SystemUI/res/values/colors.xml" "$PRODUCT_DIR/overlay/packages/apps/Launcher3/res/values/colors.xml" "$PRODUCT_DIR/overlay/packages/apps/Settings/res/values/colors.xml" "$PRODUCT_DIR/overlay/packages/SystemUI/res/values/config.xml" "$PRODUCT_DIR/overlay/packages/SystemUI/res-keyguard/values/colors.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET

def resources(path):
    root = ET.parse(path).getroot()
    return {node.attrib.get("name"): (node.text or "").strip() for node in root}

framework = resources(sys.argv[1])
assert framework.get("config_defaultNightMode") == "2", framework
assert framework.get("config_lockDayNightMode") == "false", framework

systemui = resources(sys.argv[2])
for name, expected in {
    "system_bar_background_opaque": "#FF050505",
    "status_bar_clock_color": "#FFFFFFFF",
    "qs_text": "#FFFFFFFF",
    "qs_subhead": "#99FFFFFF",
    "keyguard_affordance": "#FFFFFFFF",
    "notification_shade_background_color": "#FF080808",
    "notification_material_background_dark_color": "#FF242424",
    "navigation_bar_icon_color": "#E5FFFFFF",
    "recents_task_view_default_background_color": "#FF202020",
    "global_actions_lite_background": "#FF111111",
    "global_actions_lite_button_background": "#FF282828",
    "global_actions_lite_text": "#FFFFFFFF",
    "keyguard_shadow_color": "#99000000",
    "notification_guts_header_text_color": "#FFFFFFFF",
}.items():
    assert systemui.get(name) == expected, (name, systemui.get(name))

launcher = resources(sys.argv[3])
for name, expected in {
    "folder_background_dark": "#171717",
    "folder_text_color_dark": "#FFFFFFFF",
    "popup_color_primary_dark": "#151515",
    "pagination_indicator_dot_color_dark": "#FFFFFFFF",
    "workspace_text_color_dark": "#FFFFFFFF",
    "workspace_accent_color_dark": "#FFFFFFFF",
    "widget_picker_primary_surface_color_dark": "#171717",
    "widget_picker_title_color_dark": "#FFFFFFFF",
    "material_color_surface_dim": "#050505",
    "material_color_primary": "#FFFFFFFF",
}.items():
    assert launcher.get(name) == expected, (name, launcher.get(name))

settings = resources(sys.argv[4])
for name, expected in {
    "icon_accent": "#FFFFFFFF",
    "homepage_network_background": "#252525",
    "search_bar_background": "#1C1C1C",
    "message_bubble_outgoing": "#E5E5E5",
    "shortcut_background": "#FF242424",
    "switchbar_background_color": "#FF242424",
    "switchbar_switch_thumb_tint": "#FFFFFFFF",
    "notification_importance_button_unselected": "#FF383838",
    "back_gesture_indicator": "#FFFFFFFF",
}.items():
    assert settings.get(name) == expected, (name, settings.get(name))

qs = resources(sys.argv[5])
for name, expected in {
    "quick_settings_tiles": "default",
    "quick_settings_min_num_tiles": "6",
    "quick_qs_panel_max_tiles": "4",
    "quick_qs_panel_max_rows": "2",
    "quick_settings_num_columns": "2",
    "quick_settings_max_rows": "4",
}.items():
    assert qs.get(name) == expected, (name, qs.get(name))
tiles = qs.get("quick_settings_tiles_default", "").replace("\n", "").replace(" ", "")
assert tiles.startswith("internet,bt,flashlight,dnd"), tiles
assert "screenrecord" in tiles and "location" in tiles and "hotspot" in tiles, tiles

keyguard = resources(sys.argv[6])
assert keyguard.get("bubbleHourHandColor") == "#FFFFFFFF", keyguard
assert keyguard.get("bubbleMinuteHandColor") == "#FFBDBDBD", keyguard
PY

echo "KLAY native framework, SystemUI, Keyguard, Quick Settings, Launcher3, Settings, wallpaper, and boot animation integration tests passed."
