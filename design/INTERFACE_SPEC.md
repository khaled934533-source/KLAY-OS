# KLAY OS Interface System — Native AOSP Specification

This document is the implementation contract for the first KLAY OS interface pass. It describes the intended native Android experience; it is not a claim that every screen or interaction has already been implemented.

## 1. Visual language

- **Canvas:** near-black (#050505) in dark mode; soft white (#F7F7F7) in light mode.
- **Surfaces:** layered neutral greys with clear separation rather than gradients or decorative gold.
- **Text:** white/near-black primary text, muted secondary text, and restrained tertiary text.
- **Accent:** monochrome only in the initial release. Semantic Android colors (warning, error, success) remain distinguishable and must not be flattened into decorative monochrome.
- **Shape:** rounded surfaces with a consistent 10 / 16 / 24 / 32 dp scale. Avoid excessive pill-shaped containers.
- **Motion:** short, purposeful transitions; respect Android animator duration scale and reduced-motion preferences.

## 2. Lock screen and always-on display

### Information hierarchy
1. Large clock with a clear, high-contrast time display.
2. Date and next-alarm information below the clock.
3. Weather or other contextual content only when a supported provider is available and the user enables it.
4. Notifications grouped by application, with privacy-sensitive content hidden according to Android lock-screen settings.
5. Two lower-corner shortcuts using Android's supported Keyguard affordance mechanism.

### Behavior and accessibility
- Preserve Android Keyguard authentication, biometric flows, emergency calling, and trusted-device rules.
- Never bypass secure-lock configuration or expose notification contents against the user's privacy settings.
- Maintain accessible labels and at least 48 dp touch targets for interactive affordances.
- Respect font scaling, display size, and accessibility services.

## 3. Quick Settings and notification shade

- Use a calm, near-black shade with distinct elevated tile surfaces.
- Keep active and inactive tile states distinguishable by both contrast and labels, not color alone.
- Initial AOSP defaults: Internet, Bluetooth, Flashlight, Do Not Disturb, Airplane mode, Battery, Rotation, Screen recording, Location, and Hotspot. Mobile data remains accessible through the Internet tile and carrier support.
- Phone-first grid: four collapsed tiles across two rows; expanded grid uses two columns and up to four rows, subject to display constraints.\n- Preserve long-press behavior to open the relevant Settings page.
- Preserve long-press behavior to open the relevant Settings page.
- Keep brightness and media controls reachable without hiding notifications.
- Preserve Android notification ranking, grouping, inline replies, clear/dismiss behavior, and privacy controls.
- Do not remove carrier, emergency, privacy-indicator, or foreground-service notices.

## 4. Home screen and app discovery

- Keep the home screen visually quiet: readable icons, consistent spacing, restrained labels, and a clear dock.
- Provide app search and an alphabetically navigable app list.
- Support Android widgets, work profiles, managed devices, and accessibility shortcuts.
- Avoid hard-coded icon packs or assumptions about screen density and aspect ratio.
- Provide an obvious route to wallpaper, widgets, and home-screen settings.

## 5. Settings

- Retain complete AOSP Settings coverage and Android's existing intents/deep links.
- Group settings by user task: Network, Connected devices, Display, Sound, Notifications, Battery, Storage, Privacy, Security, Accessibility, Accounts, and System.
- Use monochrome category surfaces while preserving semantic status indicators and warning colors.
- Keep search prominent and ensure every setting remains reachable without relying on color.

## 6. System-wide quality gates

- No overlay may replace security, privacy, emergency, accessibility, or device-specific behavior.
- Every resource overlay must compile against the pinned AOSP revision; XML well-formedness alone is not proof of resource validity.
- Test both light and dark mode, large font scale, RTL layouts, landscape, multiple densities, and small/large display sizes.
- Verify touch target sizes and contrast for text, icons, and controls.
- A UI feature is complete only after a full AOSP build and emulator/device verification. Resource palette work is tracked as a first pass, not a completed redesign.

## 7. Implementation sequence

1. Stabilize the resource palette and overlay validation.
2. Build and boot the x86_64 emulator product.
3. Implement the Keyguard and notification/Quick Settings structure in native SystemUI.
4. Implement Launcher3 layout and app discovery.
5. Refine Settings while preserving upstream functionality.
6. Run accessibility, RTL, privacy, and regression checks.
