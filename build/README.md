# KLAY OS build system

## Implemented in this repository

- `scripts/bootstrap-aosp.sh` initializes and syncs the upstream AOSP manifest.
- `scripts/integrate-aosp.sh` copies the KLAY product definition into the AOSP source tree.
- `scripts/build-aosp.sh` integrates the product, selects the KLAY lunch target, and invokes the native AOSP build.
- `scripts/test-aosp-integration.sh` smoke-tests the product integration without downloading AOSP.
- `scripts/check-project.sh` validates project files and metadata.
- `scripts/validate-device-registry.py` validates exact device records and blocks unsupported compatibility claims.

KLAY OS is built as a native AOSP system image. This repository intentionally does not treat a standalone launcher APK as the operating system.

## AOSP host requirements

AOSP builds require a supported 64-bit Linux environment and the host packages, compiler/toolchain dependencies, RAM, and disk space specified by the selected AOSP release. The source checkout and build output are large. A typical 16 GB laptop should not be treated as a reliable full AOSP build host; use a suitably provisioned Linux build machine.

## KLAY AOSP product build

From the repository root:

```bash
bash scripts/bootstrap-aosp.sh
bash scripts/build-aosp.sh
```

Optional environment variables:

- `KLAY_AOSP_DIR`: AOSP checkout directory (default: `.aosp` in the repository).
- `KLAY_AOSP_TAG`: upstream AOSP tag (default: `android-15.0.0_r1`).
- `KLAY_BUILD_TARGET`: lunch target (default: `klay_x86_64-userdebug`).
- `JOBS`: parallel build/sync jobs (default: detected CPU count).

The KLAY x86_64 emulator product is a native AOSP system build target, not a physical-phone ROM.

## Physical device integration

A phone build requires all of the following to match the exact model and regional variant:

- Device tree and product makefiles.
- Kernel source/configuration and modules.
- Proprietary vendor files and firmware where required and legally redistributable.
- Partition, boot, recovery, and verified-boot configuration.
- A verified bootloader unlock and recovery path.

## Release integrity

Every release build must record the AOSP manifest URL and revision, device-tree and kernel commit SHAs, vendor-file provenance/licensing, build environment, and SHA-256 checksums. Never publish a test artifact as a supported release without target-device boot and hardware validation.
