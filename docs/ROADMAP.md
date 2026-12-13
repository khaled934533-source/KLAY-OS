# KLAY OS Engineering Roadmap

## Phase 0 — Shared multi-device foundation
- [x] Create the KLAY OS repository foundation.
- [x] Define the monochrome and lightweight product direction.
- [x] Record device bring-up requirements.
- [x] Add a structured exact-model device registry with CI validation.
- [x] Define the initial AOSP Android 15 source baseline.
- [x] Register a KLAY-branded x86_64 emulator product.
- [x] Add the first native framework overlay and integration smoke test.
- [x] Design and validate a versioned exact-device manifest covering firmware, bootloader/recovery, kernel/device-tree sources, vendor licensing, partition layout, and test evidence.
- [ ] Identify candidate device families across multiple manufacturers; verify exact variants individually.

## Phase 1 — Common platform and interface
- [x] Add a script that integrates the KLAY product definition into a synced AOSP source tree.
- [x] Add an automated smoke test for product and framework-overlay integration.
- [ ] Establish and validate the reproducible AOSP source/build workflow with a clean full-source build.
- [x] Define the native interface behavior and accessibility contract for lock screen, Quick Settings, notifications, Launcher3, and Settings.
- [ ] Produce high-fidelity screen layouts and implement the corresponding native SystemUI/Launcher3 interactions.
- [x] Add the first verified monochrome Launcher3 resource overlay to the native system product.
- [x] Extend Launcher3's dark workspace, widget picker, and Material surface tokens with a monochrome palette.
- [x] Add the first verified monochrome Settings resource overlay to the native system product.
- [x] Extend the Settings palette to shortcut surfaces, switch bars, and notification controls.
- [ ] Customize Launcher3 layout, icon treatment, search, app library, and interaction behavior.
- [x] Add first-pass native SystemUI monochrome resource overlays to the AOSP product, including notification shade, keyguard affordances, navigation, recents, and volume surfaces.
- [x] Add monochrome Keyguard bubble-clock accents and system power/user-switcher surfaces.
- [x] Generate and package a KLAY monochrome boot animation into the native system image.
- [x] Generate and integrate the default monochrome KLAY wallpaper through the native framework resource overlay.
- [x] Set native Quick Settings default stock tiles and a compact phone-first grid through SystemUI resource configuration.
- [ ] Redesign quick-settings visuals, notification shade structure, and lock-screen behavior in native SystemUI.
- [ ] Profile idle RAM, app launch time, battery use, and thermal behavior; optimize based on measurements.

## Phase 2 — Device integration from the start
- [x] Create a repeatable device-onboarding template with product, board, and registry examples.
- [ ] Add a separate product configuration for each exact supported model/variant.
- [ ] Integrate the matching device tree, kernel source/configuration, vendor blobs, and hardware interfaces.
- [ ] Track bootloader unlockability, partition scheme, firmware prerequisites, and recovery path per device.
- [ ] Build a device matrix spanning available chipsets and manufacturers; never assume family-level compatibility.
- [ ] Keep shared platform changes separate from device-specific adaptations.

## Phase 3 — Platform features
- [ ] Validate Android app installation and runtime compatibility on every supported target.
- [ ] Validate APK sideloading through Android's package installer.
- [ ] Design KLAY Store package signing, update verification, and app safety review before implementation.
- [ ] Validate permissions, verified boot, encryption, OTA, and rollback behavior per device.

## Phase 4 — Device validation
- [ ] Test calls, mobile data, Wi-Fi, Bluetooth, GPS, camera, audio, sensors, biometrics, and charging.
- [ ] Run Android Compatibility Test Suite (CTS) and relevant vendor tests where applicable.
- [ ] Run stability, thermal, battery, memory, and performance tests on each exact device variant.
- [ ] Publish a clear compatibility status for every device: experimental, testing, supported, or unsupported.

## Phase 5 — Release
- [ ] Produce signed, reproducible build artifacts for each supported device target.
- [ ] Publish checksums, release notes, known issues, firmware prerequisites, and recovery instructions.
- [ ] Distribute only images that match explicitly listed device variants.

## Release gates

A build must not be called **bootable** until it has successfully booted on its intended target. It must not be called **daily-driver ready** until core hardware, security, update, and stability testing passes. Support for one model never implies support for every model in the same product family.
