# KLAY AOSP emulator product

This directory registers the first KLAY-branded AOSP product, `klay_x86_64`.
It inherits the upstream `aosp_x86_64` product and applies KLAY product
identity plus native framework, SystemUI, Launcher3, and Settings resource overlays.

## Native framework overlay

The product includes the overlay under `overlay/frameworks/base/core/res`.
It sets Android's default UI mode to dark while leaving the system day/night
setting changeable by the user. The overlay is registered in the product
makefile with `PRODUCT_PACKAGE_OVERLAYS` and is copied into the AOSP tree by
`scripts/integrate-aosp.sh`.

## SystemUI and Quick Settings overlays

The SystemUI color overlay establishes the first monochrome pass for the status bar, notification shade, navigation bar, keyguard affordances, recents, and volume surfaces. A separate native SystemUI config overlay sets the initial Quick Settings tile order to Internet, Bluetooth, Flashlight, Do Not Disturb, Airplane mode, Battery, Rotation, Screen recording, Location, and Hotspot, using upstream AOSP stock tile identifiers. The same config defines a phone-first grid: four collapsed tiles, two columns, and up to four expanded rows. This is a native layout configuration, not a full visual redesign of tile shapes or shade animations.

## Launcher and Settings overlays

The Launcher3 overlay applies the initial monochrome palette to folders, popup surfaces, and workspace indicators. The Settings overlay applies neutral dashboard category colors and selected search/setup surfaces. These are native resource overrides, not a finished redesign of either app.

## Native default wallpaper

`scripts/generate-wallpaper.py` creates a 1080x2400 monochrome KLAY wallpaper and places it at the AOSP framework overlay resource `frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png`. This makes it the framework's built-in default wallpaper for a clean user-data setup; an existing user-selected wallpaper is not overwritten by an upgrade.

## Native boot animation

`scripts/generate-bootanimation.py` creates a 24-frame, monochrome KLAY animation using only the Python standard library. `scripts/integrate-aosp.sh` generates the archive inside the AOSP product tree, and the product makefile installs it at `system/media/bootanimation.zip`. The integration smoke test verifies the archive, frame count, and animation descriptor.

## Build and run

From the repository root:

```bash
bash scripts/bootstrap-aosp.sh
bash scripts/build-aosp.sh
bash scripts/run-emulator.sh
```

The default lunch target is `klay_x86_64-userdebug`. Override it with
`KLAY_BUILD_TARGET` only when intentionally building another registered target.
The run script expects the generated `out/target/product/generic_x86_64/system.img`
and an Android Emulator executable available in `PATH`. Extra emulator
arguments can be appended to the run command.

A successful repository validation is not proof that the full AOSP image
builds or boots. The image is considered bootable only after a real emulator
boot has been observed and recorded.

## Scope

This product is for the generic x86_64 emulator development path. It does not
contain a device tree, kernel, firmware, or vendor blobs for any physical phone.
A phone target must be registered separately with its exact model and variant,
and must pass the hardware validation gates in `device/README.md`.
