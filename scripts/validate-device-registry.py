#!/usr/bin/env python3
"""Validate KLAY OS device support metadata without claiming untested support."""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = ROOT / "device" / "registry.json"
STATUSES = {"unsupported", "research", "bring-up", "experimental", "supported"}
REQUIRED = {
    "manufacturer", "model", "variant", "codename", "soc",
    "bootloader", "kernel", "deviceTree", "vendorBlobs", "status"
}


def fail(message: str) -> None:
    print(f"Device registry error: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    try:
        data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(str(exc))

    if data.get("schemaVersion") != 1:
        fail("schemaVersion must be 1")
    devices = data.get("devices")
    if not isinstance(devices, list):
        fail("devices must be an array")

    seen = set()
    for index, device in enumerate(devices):
        if not isinstance(device, dict):
            fail(f"devices[{index}] must be an object")
        missing = REQUIRED - device.keys()
        if missing:
            fail(f"devices[{index}] missing: {', '.join(sorted(missing))}")
        for key in REQUIRED:
            if not isinstance(device[key], str) or not device[key].strip():
                fail(f"devices[{index}].{key} must be a non-empty string")
        if device["status"] not in STATUSES:
            fail(f"devices[{index}].status must be one of {sorted(STATUSES)}")
        identity = (device["manufacturer"].casefold(),
                    device["model"].casefold(),
                    device["variant"].casefold())
        if identity in seen:
            fail(f"duplicate exact device identity at devices[{index}]")
        seen.add(identity)
        if device["status"] == "supported":
            evidence = device.get("validation")
            if not isinstance(evidence, dict) or not evidence.get("bootTested") or not evidence.get("coreHardwareTested"):
                fail(f"devices[{index}] cannot be marked supported without boot and core-hardware test evidence")
    print(f"Device registry valid: {len(devices)} device entries.")


if __name__ == "__main__":
    main()
