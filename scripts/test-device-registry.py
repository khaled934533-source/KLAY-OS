#!/usr/bin/env python3
"""Regression tests for exact-device registry support gates."""
import contextlib
import importlib.util
import io
import json
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location(
    "validate_device_registry", ROOT / "scripts/validate-device-registry.py"
)
VALIDATOR = importlib.util.module_from_spec(SPEC)
assert SPEC.loader is not None
SPEC.loader.exec_module(VALIDATOR)


def sample_device(status="research", passed=False):
    return {
        "manufacturer": "Example",
        "model": "Example Phone",
        "variant": "Global",
        "codename": "example",
        "soc": "Example SoC",
        "androidVersion": "Android 15",
        "firmware": "example-firmware",
        "bootloader": {
            "unlockStatus": "unknown",
            "unlockMethod": "RESEARCH_REQUIRED",
            "recoveryPath": "RESEARCH_REQUIRED",
        },
        "kernel": {
            "source": "RESEARCH_REQUIRED",
            "revision": "RESEARCH_REQUIRED",
            "license": "RESEARCH_REQUIRED",
        },
        "deviceTree": {
            "source": "RESEARCH_REQUIRED",
            "revision": "RESEARCH_REQUIRED",
        },
        "vendorBlobs": {
            "source": "RESEARCH_REQUIRED",
            "version": "RESEARCH_REQUIRED",
            "licenseStatus": "RESEARCH_REQUIRED",
        },
        "partitionLayout": {
            "scheme": "RESEARCH_REQUIRED",
            "dynamicPartitions": False,
            "slotScheme": "unknown",
        },
        "status": status,
        "validation": {
            "bootTested": passed,
            "coreHardwareTested": passed,
            "hardwareTests": {
                "displayTouch": passed,
                "telephony": passed,
                "wifiBluetooth": passed,
                "cameraAudio": passed,
                "sensorsBiometrics": passed,
                "charging": passed,
                "encryptionUpdates": passed,
            },
        },
    }


def run_registry(devices):
    payload = {
        "schemaVersion": 2,
        "project": "KLAY OS",
        "policy": "test",
        "devices": devices,
    }
    with tempfile.TemporaryDirectory() as temp:
        path = Path(temp) / "registry.json"
        path.write_text(json.dumps(payload), encoding="utf-8")
        previous = VALIDATOR.REGISTRY
        VALIDATOR.REGISTRY = path
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                VALIDATOR.main()
        finally:
            VALIDATOR.REGISTRY = previous


def expect_rejection(devices):
    try:
        with contextlib.redirect_stderr(io.StringIO()):
            run_registry(devices)
    except SystemExit as exc:
        assert exc.code == 1
        return
    raise AssertionError("Invalid registry unexpectedly passed validation")


run_registry([sample_device()])
expect_rejection([sample_device(status="supported", passed=False)])
run_registry([sample_device(status="supported", passed=True)])
duplicate = sample_device()
expect_rejection([duplicate, duplicate.copy()])

malformed_enum = sample_device()
malformed_enum["bootloader"]["unlockStatus"] = {}
expect_rejection([malformed_enum])

malformed_slot = sample_device()
malformed_slot["partitionLayout"]["slotScheme"] = []
expect_rejection([malformed_slot])

malformed_status = sample_device()
malformed_status["status"] = {}
expect_rejection([malformed_status])

print("Device registry policy tests passed.")
