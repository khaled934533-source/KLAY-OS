# Physical device onboarding template

This directory is a starting point for a **new exact phone variant**. It is documentation and example configuration only; it is not a buildable device tree and must not be copied into a release build unchanged.

## Before creating a device target

1. Record manufacturer, exact model number, region/carrier variant, codename, and SoC.
2. Verify the bootloader policy and document a recovery path.
3. Identify the matching device tree, kernel source/configuration, firmware, and vendor blobs. Record their source and licensing status.
4. Determine the partition layout, boot image format, dynamic partition metadata, and required firmware baseline.
5. Create a dedicated directory such as `device/<vendor>/<codename>/`; do not reuse another model's BoardConfig or vendor files.
6. Add an exact entry to `device/registry.json` with status `research` or `bring-up`.
7. Build and test the exact variant. Only mark it `supported` after boot and core hardware evidence exists.

## Example files

- `AndroidProducts.mk.example` — product registration pattern.
- `device.mk.example` — common device package and overlay pattern.
- `BoardConfig.mk.example` — board configuration fields that must be researched for the target.

All values written as `REPLACE_...` are deliberate placeholders. Never guess them.

## Device manifest fields

`device-entry.json.example` follows the version 2 manifest contract. It records the exact Android/firmware baseline, bootloader unlock status and recovery path, kernel and device-tree source revisions, vendor-blob provenance/licensing, partition scheme, dynamic-partition and slot layout, and explicit validation evidence. Keep unknown facts marked as `RESEARCH_REQUIRED` or `unknown`; never replace them with guesses.

A device may be marked `supported` only after the boot test, core-hardware test, and every required hardware test in the manifest are recorded as passing. A successful build alone does not satisfy this gate.

## Required validation evidence

Record boot results and separate tests for display/touch, telephony, Wi-Fi, Bluetooth, camera, audio, sensors, biometrics, charging, encryption, and update behavior. A successful compile is not a successful device bring-up.
