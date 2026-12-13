#!/usr/bin/env python3
"""Validate KLAY's AOSP resource overlay XML and monochrome palette contract."""
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
OVERLAY_ROOT = ROOT / "device/klay/emulator/overlay"
COLOR_RE = re.compile(r"^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$")
errors = []
files = sorted(OVERLAY_ROOT.rglob("*.xml"))
if not files:
    errors.append(f"No overlay XML files found under {OVERLAY_ROOT}")

for path in files:
    try:
        root = ET.parse(path).getroot()
    except ET.ParseError as exc:
        errors.append(f"{path.relative_to(ROOT)}: invalid XML: {exc}")
        continue
    if root.tag != "resources":
        errors.append(f"{path.relative_to(ROOT)}: root element must be <resources>")
        continue
    seen = set()
    for node in root:
        name = node.attrib.get("name")
        if not name:
            errors.append(f"{path.relative_to(ROOT)}: <{node.tag}> has no name")
            continue
        if name in seen:
            errors.append(f"{path.relative_to(ROOT)}: duplicate resource name {name}")
        seen.add(name)
        if node.tag == "color":
            value = (node.text or "").strip()
            if not COLOR_RE.fullmatch(value):
                errors.append(f"{path.relative_to(ROOT)}: color {name} has invalid literal {value!r}")
                continue
            rgb = value[-6:]
            if not (rgb[0:2].lower() == rgb[2:4].lower() == rgb[4:6].lower()):
                errors.append(f"{path.relative_to(ROOT)}: color {name} is not monochrome: {value}")

if errors:
    print("\n".join(f"ERROR: {item}" for item in errors), file=sys.stderr)
    raise SystemExit(1)
print(f"Validated {len(files)} KLAY overlay XML file(s).")
