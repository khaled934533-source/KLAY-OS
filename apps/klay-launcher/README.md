# KLAY Launcher

KLAY Launcher is the first executable KLAY OS user-interface component. It is an Android HOME activity with a monochrome home screen, live clock, app search, launchable app grid, and a shortcut to Android Settings.

## Build

The module is built by the repository's Android CI workflow. Its debug APK is a launcher application for testing on Android; it is not a KLAY OS ROM and does not replace Android System UI, framework, kernel, or vendor components.

## Current limitations

- App tiles use generated initials rather than a finished icon pack.
- Home layout and search are an initial implementation, not the final complete KLAY design system.
- It runs as a normal Android app. Installing it does not replace the operating system.
- APK installation and permission prompts remain controlled by Android.
