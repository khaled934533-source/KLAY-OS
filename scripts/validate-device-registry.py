#!/usr/bin/env python3
"""Validate exact KLAY OS device manifests and support evidence."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "device" / "registry.json"
STATUSES = {"unsupported", "research", "bring-up", "experimental", "supported"}
HARDWARE_TESTS = {
    "displayTouch", "telephony", "wifiBluetooth", "cameraAudio",
    "sensorsBiometrics", "charging", "encryptionUpdates",
}
TOP_LEVEL_STRINGS = {
    "manufacturer", "model", "variant", "codename", "soc",
    "androidVersion", "firmware",
}


def fail(message: str) -> None:
    print(f"Device registry error: {message}", file=sys.stderr)
    raise SystemExit(1)


def require_text(value: object, field: str) -> None:
    if not isinstance(value, str) or not value.strip():
        fail(f"{field} must be a non-empty string")


def require_object(value: object, field: str, keys: set[str]) -> dict:
    if not isinstance(value, dict):
        fail(f"{field} must be an object")
    missing = keys - value.keys()
    if missing:
        fail(f"{field} missing: {', '.join(sorted(missing))}")
    return value


def validate_device(device: object, index: int) -> tuple[str, str, str]:
    prefix = f"devices[{index}]"
    if not isinstance(device, dict):
        fail(f"{prefix} must be an object")

    required = TOP_LEVEL_STRINGS | {
        "bootloader", "kernel", "deviceTree", "vendorBlobs",
        "partitionLayout", "status", "validation",
    }
    missing = required - device.keys()
    if missing:
        fail(f"{prefix} missing: {', '.join(sorted(missing))}")

    for key in TOP_LEVEL_STRINGS:
        require_text(device[key], f"{prefix}.{key}")

    bootloader = require_object(
        device["bootloader"], f"{prefix}.bootloader",
        {"unlockStatus", "unlockMethod", "recoveryPath"},
    )
    if not isinstance(bootloader["unlockStatus"], str) or bootloader["unlockStatus"] not in {
        "unknown", "locked", "unlockable", "unlocked", "not-applicable"
    }:
        fail(f"{prefix}.bootloader.unlockStatus is invalid")
    for key in ("unlockMethod", "recoveryPath"):
        require_text(bootloader[key], f"{prefix}.bootloader.{key}")

    for section, keys in {
        "kernel": {"source", "revision", "license"},
        "deviceTree": {"source", "revision"},
        "vendorBlobs": {"source", "version", "licenseStatus"},
    }.items():
        obj = require_object(device[section], f"{prefix}.{section}", keys)
        for key in keys:
            require_text(obj[key], f"{prefix}.{section}.{key}")

    partitions = require_object(
        device["partitionLayout"], f"{prefix}.partitionLayout",
        {"scheme", "dynamicPartitions", "slotScheme"},
    )
    require_text(partitions["scheme"], f"{prefix}.partitionLayout.scheme")
    if not isinstance(partitions["dynamicPartitions"], bool):
        fail(f"{prefix}.partitionLayout.dynamicPartitions must be boolean")
    if not isinstance(partitions["slotScheme"], str) or partitions["slotScheme"] not in {"unknown", "a-only", "a/b", "virtual-ab"}:
        fail(f"{prefix}.partitionLayout.slotScheme is invalid")

    status = device["status"]
    if not isinstance(status, str) or status not in STATUSES:
        fail(f"{prefix}.status must be one of {sorted(STATUSES)}")

    validation = require_object(
        device["validation"], f"{prefix}.validation",
        {"bootTested", "coreHardwareTested", "hardwareTests"},
    )
    for key in ("bootTested", "coreHardwareTested"):
        if not isinstance(validation[key], bool):
            fail(f"{prefix}.validation.{key} must be boolean")

    tests = require_object(
        validation["hardwareTests"], f"{prefix}.validation.hardwareTests",
        HARDWARE_TESTS,
    )
    for key in HARDWARE_TESTS:
        if not isinstance(tests[key], bool):
            fail(f"{prefix}.validation.hardwareTests.{key} must be boolean")

    if status == "supported":
        if not validation["bootTested"] or not validation["coreHardwareTested"]:
            fail(f"{prefix} cannot be supported without boot and core-hardware evidence")
        failed = sorted(key for key in HARDWARE_TESTS if not tests[key])
        if failed:
            fail(f"{prefix} cannot be supported; hardware tests incomplete: {', '.join(failed)}")

    return (
        device["manufacturer"].casefold(),
        device["model"].casefold(),
        device["variant"].casefold(),
    )


def main() -> None:
    try:
        data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(str(exc))

    if not isinstance(data, dict):
        fail("manifest root must be an object")

    if "schemaVersion" not in data:
        validate_device(data, 0)
        print("Standalone exact-device manifest structure valid.")
        return

    if data.get("schemaVersion") != 2:
        fail("schemaVersion must be 2")
    devices = data.get("devices")
    if not isinstance(devices, list):
        fail("devices must be an array")

    seen = set()
    for index, device in enumerate(devices):
        identity = validate_device(device, index)
        if identity in seen:
            fail(f"duplicate exact device identity at devices[{index}]")
        seen.add(identity)

    print(f"Device registry valid: {len(devices)} exact device entries.")


if __name__ == "__main__":
    main()
