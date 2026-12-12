# KLAY OS

**KLAY OS** is an AOSP-based mobile operating system project designed from day one for broad support across Android phones—not a single-device ROM.

> Project status: **Foundation / multi-device architecture planning; no flashable builds yet**

## Product direction

- One shared KLAY OS platform and experience across supported Android devices.
- Device-specific compatibility layers and build configurations for different chipsets and hardware.
- Deep black, clean white, and carefully controlled neutral greys.
- Original KLAY visual language; not an iOS or stock Android clone.
- Native Android application compatibility.
- APK sideloading through Android's package installer and platform security controls.
- Lightweight defaults: restrained background services, efficient animations, and careful memory use.

## Multi-device strategy

KLAY OS targets a broad range of Android devices from the start. It will use a shared platform foundation with separate device configurations, kernels, and vendor components where required. There is no honest way to promise one identical flashable image for every phone: hardware, bootloader policies, partition layouts, and vendor drivers differ. Support will be declared per exact model and variant after validation.

## Repository map

- `docs/PRODUCT_VISION.md` — product and interface principles.
- `docs/ROADMAP.md` — staged multi-device engineering plan.
- `docs/DEVICE_REQUIREMENTS.md` — device support requirements.
- `design/tokens.json` — initial monochrome design tokens.
- `device/klay/` — device bring-up notes and future product configuration.
- `build/` — build environment and release notes.

## Important

This repository is the project foundation, not a flashable ROM yet. Real phone builds require matching device trees, kernel sources, vendor blobs, product configurations, and a reproducible AOSP build environment. Do not flash experimental images onto a daily-use phone.

Google Play is not included automatically with AOSP. Google Mobile Services distribution requires Google's separate compatibility and licensing process.

## First engineering milestone

Define the shared multi-device architecture and a repeatable device-onboarding process before claiming support for any phone.
