# KLAY OS

**KLAY OS** is an Android Open Source Project (AOSP)-based mobile operating system project with an original monochrome interface identity.

> Project status: **Foundation / device bring-up not started**

## Product direction

- Deep black, clean white, and carefully controlled neutral greys.
- Original KLAY visual language; not an iOS or stock Android clone.
- Native Android application compatibility.
- APK sideloading with Android's package installer and platform security controls.
- A device-specific system image only after a supported phone and its vendor/kernel requirements are identified.

## Repository map

- `docs/PRODUCT_VISION.md` — product and interface principles.
- `docs/ROADMAP.md` — staged engineering plan.
- `docs/DEVICE_REQUIREMENTS.md` — device support requirements.
- `design/tokens.json` — initial monochrome design tokens.
- `device/klay/` — device bring-up notes and future product configuration.
- `build/` — build environment and release notes.

## Important

This repository is the project foundation, not a flashable ROM yet. A real phone build requires an exact supported device, matching device tree, kernel source, vendor blobs, and a reproducible AOSP build environment. Do not flash experimental images onto a daily-use phone.

Google Play is not included automatically with AOSP. Google Mobile Services distribution requires Google's separate compatibility and licensing process.

## First milestone

Establish the visual system and select a target phone before adding device-specific AOSP product files or claiming a bootable build.
