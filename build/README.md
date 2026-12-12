# KLAY OS build system

## Implemented in this repository

- `scripts/bootstrap-aosp.sh` installs the Repo launcher when needed, initializes the upstream AOSP manifest, and syncs the selected source tag.
- `scripts/build-aosp.sh` enters the AOSP build environment and builds the generic `aosp_x86_64-userdebug` target by default.
- `scripts/check-project.sh` validates the repository's design JSON, shell syntax, and required project files.
- The default source baseline is `android-15.0.0_r1`; it can be overridden with `KLAY_AOSP_TAG`.

## Host requirements

AOSP builds require a supported 64-bit Linux environment and the host packages, compiler/toolchain dependencies, RAM, and disk space specified by the selected AOSP release. The source checkout and build output are large. A typical 16 GB laptop should not be treated as a reliable full AOSP build host; use a suitably provisioned Linux build machine.

## First generic build

From the repository root:

```bash
bash scripts/bootstrap-aosp.sh
bash scripts/build-aosp.sh
```

Optional environment variables:

- `KLAY_AOSP_DIR`: AOSP checkout directory (default: `.aosp` in the repository).
- `KLAY_AOSP_TAG`: upstream AOSP tag (default: `android-15.0.0_r1`).
- `KLAY_BUILD_TARGET`: lunch target (default: `aosp_x86_64-userdebug`).
- `JOBS`: parallel build/sync jobs (default: detected CPU count).

## Scope and limitations

The generic x86_64 target is intended for emulator development and CI experimentation. It is not a physical-phone ROM. It does not include KLAY's completed System UI, launcher, product applications, or any device-specific kernel/vendor integration yet.

A physical device build requires all of the following to match the exact model and regional variant:

- Device tree and product makefiles.
- Kernel source/configuration and modules.
- Proprietary vendor files and firmware where required and legally redistributable.
- Partition, boot, recovery, and verified-boot configuration.
- A verified bootloader unlock and recovery path.

## Release integrity

Every release build must record the AOSP manifest URL and revision, device-tree and kernel commit SHAs, vendor-file provenance/licensing, build environment, and SHA-256 checksums. Never publish a test artifact as a supported release without target-device boot and hardware validation.
