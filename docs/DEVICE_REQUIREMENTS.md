# Device Support Requirements

A phone OS image is hardware-specific. The word "phone" is not enough to select a safe build target.

## Required target information

Provide:
- Manufacturer and exact model number (not only the marketing family name).
- Regional/carrier variant.
- Current Android version and build number.
- SoC/platform if known.
- Whether the bootloader can be officially unlocked.
- Whether the device has an available AOSP device tree, kernel source, and required vendor blobs.

## Why this matters

Display, touch, modem, Wi-Fi, Bluetooth, camera, audio, fingerprint, and power-management support depend on device-specific kernel drivers and vendor components. A generic AOSP build cannot safely replace these.

## Target selection policy

1. Prefer a device with documented bootloader unlocking.
2. Prefer an actively maintained AOSP community device tree.
3. Verify exact model and region before downloading or flashing anything.
4. Keep the original firmware and a tested recovery route.
5. Never flash an image built for a different model or variant.

## Current status

**Target device: not selected.**

No device-specific product makefiles, kernel configuration, vendor blobs, or flashable images should be generated until the target is confirmed.
