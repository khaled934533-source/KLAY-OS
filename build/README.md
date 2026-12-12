# Build strategy

## Current stage

The repository currently contains project documentation and design tokens only. It does not yet contain the AOSP source tree or a device-specific build configuration.

## Planned build environment

- 64-bit Linux build host.
- AOSP-required host packages and toolchain for the selected Android release.
- Adequate RAM and disk space for the chosen AOSP branch.
- Repo tool and pinned manifest/revision.
- Device tree, kernel source, and vendor files matching the exact target variant.

## Reproducibility

Every release build should record:
- AOSP manifest URL and revision.
- Device-tree and kernel commit SHAs.
- Vendor blob source and licensing notes.
- Build commands and environment.
- Artifact SHA-256 checksums.

Never publish a test artifact as a supported release without target-device boot and hardware validation.
