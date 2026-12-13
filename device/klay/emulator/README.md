# KLAY AOSP emulator product

This directory registers the first KLAY-branded AOSP product, `klay_x86_64`.
It inherits the upstream `aosp_x86_64` product and applies KLAY product
identity plus the first native framework resource overlay.

## Native framework overlay

The product includes the overlay under `overlay/frameworks/base/core/res`.
It sets Android's default UI mode to dark while leaving the system day/night
setting changeable by the user. The overlay is registered in the product
makefile with `PRODUCT_PACKAGE_OVERLAYS` and is copied into the AOSP tree by
`scripts/integrate-aosp.sh`.

## Build

From the repository root:

```bash
bash scripts/bootstrap-aosp.sh
bash scripts/build-aosp.sh
```

The default lunch target is `klay_x86_64-userdebug`. Override it with
`KLAY_BUILD_TARGET` only when intentionally building another registered target.

## Scope

This product is for the generic x86_64 emulator development path. It does not
contain a device tree, kernel, firmware, or vendor blobs for any physical phone.
A phone target must be registered separately with its exact model and variant,
and must pass the hardware validation gates in `device/README.md`.
