# KLAY device integration

This directory will contain KLAY's AOSP product and device integration after a target phone is selected.

Expected future structure (names are illustrative until a real device is selected):

- device/<vendor>/<codename>/ — device configuration and product makefiles.
- vendor/<vendor>/<codename>/ — proprietary vendor files where redistribution is permitted.
- kernel/<vendor>/<platform>/ — matching kernel source and configuration.

Do not add guessed device codenames, generic vendor blobs, or unverified kernel configurations. Device integration must be based on the exact model and a known-good source tree.
