# KLAY OS platform architecture

## Shared platform

KLAY OS is developed as a source-based Android platform derived from AOSP.
The shared platform owns common framework changes, product policy, default
configuration, first-party system components, security policy, and release
engineering.

The initial source baseline is Android 15 tag `android-15.0.0_r1`. A baseline
change must update the bootstrap default and this document together, then pass
the repository checks and a clean source/build validation.

## Product layers

1. **Shared platform** — common KLAY behavior that should not depend on a phone.
2. **Product configuration** — packages, product properties, resource overlays,
   and feature declarations for a build target.
3. **Device configuration** — exact model/variant configuration, board settings,
   partition layout, boot image integration, and device-specific init.
4. **Hardware dependencies** — kernel source/configuration, firmware, vendor
   interfaces, and proprietary blobs where legally and technically required.
5. **Validation profile** — boot, radio, connectivity, camera, audio, sensors,
   encryption, update, and compatibility test evidence.

## Current native integration

The emulator product includes native framework, SystemUI, Launcher3, and Settings resource overlays.
The framework overlay at
`device/klay/emulator/overlay/frameworks/base/core/res/res/values/config.xml`
selects Android's native dark UI mode as the initial default while leaving
day/night mode changes unlocked for the user. The SystemUI overlay at
`device/klay/emulator/overlay/packages/SystemUI/res/values/colors.xml` sets
neutral system-bar, clock, notification-shade, keyguard affordance, keyguard shadow, power menu, user-switcher, navigation, recents, and notification-control colors. The same standard SystemUI overlay also neutralizes the built-in bubble-clock hands.
The Launcher3 overlay applies a monochrome palette to folders, popups, workspace text and indicators, widget-picker surfaces, and Android 15 Material color tokens. The Settings overlay neutralizes dashboard category colors, search and setup surfaces, shortcut backgrounds, switch bars, and notification controls. These are resource-level styling passes, not a finished redesign.
The product makefile registers these resources through
`PRODUCT_PACKAGE_OVERLAYS`, so they are part of the system product build rather
than a separately installed app. Product integration also generates the KLAY
monochrome default wallpaper into the framework's `default_wallpaper` resource
and packages a generated 24-frame boot animation at `system/media/bootanimation.zip`.

This is the first pass of native system styling, not a complete KLAY visual
redesign. Custom quick-settings layouts, lock-screen design, deeper Launcher3
behavior, Settings layout refinement, and branded system components remain
future implementation work.

## Build host requirements

The full AOSP build path runs `scripts/check-build-host.sh` before source synchronization and compilation. It reports available CPU threads, RAM, and free workspace storage. The default recommendations are 64 GiB RAM and 400 GiB free disk; these are warnings unless `KLAY_STRICT_BUILD_HOST=1` is set. Thresholds can be adjusted with `KLAY_MIN_RAM_GB` and `KLAY_MIN_DISK_GB`. Passing this preflight does not guarantee that a build will finish; the exact AOSP revision may require additional host packages and resources.

## Current target

`device/klay/emulator` registers `klay_x86_64-userdebug`, an AOSP emulator
product used to validate the shared source and KLAY product identity. It is not
a physical-phone port and must never be listed as phone support.

## Device support policy

Every physical target must have its own exact manufacturer, model, regional
variant, codename, chipset, bootloader state, partition layout, kernel source,
device tree, and vendor dependency record. A family name is not sufficient.
The registry validator blocks a target from being marked `supported` until
boot and core-hardware evidence are recorded.

## Security and distribution

Release builds must use controlled signing keys, verified boot integration,
reproducible build metadata, checksums, and a documented recovery path. Private
signing keys must never be committed to this repository. Google Mobile Services
are not part of the AOSP baseline and require separate Google approval.
