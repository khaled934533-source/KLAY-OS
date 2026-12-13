# Device Support Requirements

KLAY OS is designed for broad Android-phone coverage from the beginning. Device support is handled through a shared platform plus explicit per-device integrations. A phone OS image is hardware-specific; there is no single safe image that can be flashed to every Android phone.

## Required target information

For each device entry, record:
- Manufacturer, exact model number, and regional/carrier variant.
- SoC/platform and supported bootloader mode.
- Current Android version, firmware/build fingerprint, and partition layout.
- Bootloader unlock policy and documented unlock procedure.
- Availability and licensing status of device tree, kernel source, firmware, and vendor blobs.
- Recovery method and known hardware limitations.

## Architecture

1. **Shared KLAY platform:** common AOSP base, KLAY system applications, overlays, settings, security policy, and update framework.
2. **Device configuration:** product makefiles, init configuration, fstab, partition metadata, and device-specific overlays.
3. **Kernel and vendor integration:** matching kernel source/configuration, modules, firmware, proprietary vendor components, and hardware interfaces.
4. **Validation profile:** automated and manual test results tied to the exact model and variant.

## Hardware coverage

Display, touch, modem, Wi-Fi, Bluetooth, camera, audio, fingerprint, sensors, and power management depend on device-specific drivers and vendor components. Similar model names do not guarantee compatible hardware.

## Device onboarding policy

1. Confirm the exact model and regional variant.
2. Verify bootloader unlockability and a safe recovery path.
3. Locate and review matching device tree, kernel source, firmware, and vendor blobs.
4. Build in an isolated target configuration; never reuse another model's image.
5. Test boot and core hardware before marking a device supported.
6. Record known issues and publish only images explicitly matched to the device.

## Reusable onboarding starter

Use `device/template/` as a checklist and example skeleton when starting a new exact device target. The `.example` files contain explicit placeholders and are not buildable as-is. Do not promote a device beyond `research` until its exact identity, bootloader policy, source availability, and recovery path have been verified.

## Compatibility status

Each exact model/variant must be labeled as one of:
- **Unsupported:** no verified integration.
- **Research:** sources and unlock path are being evaluated.
- **Bring-up:** development build is being tested.
- **Experimental:** boots, but core features or stability may be incomplete.
- **Supported:** required hardware, security, and stability tests pass.

## Current status

**No phone model is validated yet.** The project has no device-specific product makefiles, kernel configuration, vendor blobs, or flashable images. Broad support is the architectural target, not a claim of current compatibility.
