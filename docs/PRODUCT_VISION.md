# KLAY OS — Product Vision

## Identity

KLAY OS should feel calm, precise, premium, lightweight, and unmistakably its own. The interface is monochrome by default: near-black surfaces, crisp white typography, and restrained grey hierarchy.

## Multi-device principle

Broad Android-device support is a first-class architectural requirement from the beginning, not a later expansion phase. KLAY OS will maintain:

- **Shared platform layer:** common AOSP base, KLAY framework customizations, system applications, visual language, and update policy.
- **Hardware adaptation layer:** device-specific kernel, hardware abstraction implementations, vendor components, partition configuration, and boot integration.
- **Device profiles:** explicit model/variant metadata and build targets, with compatibility status tracked per device.
- **Common validation suite:** repeatable checks for boot, telephony, connectivity, camera, audio, sensors, power, security, and OTA behavior.

A single universal image for every Android phone is not technically realistic. The goal is one coherent OS platform that can produce validated device-specific builds wherever the hardware and bootloader permit it.

## Lightweight principles

1. Keep default background services to the minimum needed for core functions.
2. Avoid heavy blur, continuous animation, and unnecessary visual effects.
3. Prefer efficient system components and measured memory use.
4. Preserve Android security, permission controls, encryption, and verified boot where supported.
5. Provide reduced-motion and accessible display options.
6. Measure battery, memory, thermal behavior, and responsiveness on each supported device; do not claim performance gains without testing.

## Visual principles

1. **OLED-first dark canvas** — use near-black backgrounds without making every surface visually flat.
2. **White as the signal** — primary actions and important information use clean white.
3. **Depth through layers** — distinguish surfaces with spacing and subtle tonal shifts; use blur sparingly.
4. **Typography before decoration** — clear hierarchy, generous spacing, consistent alignment.
5. **Motion with purpose** — short, coherent transitions; avoid excessive bounce or decorative animation.
6. **Accessibility** — readable contrast, scalable text, touch targets, and reduced-motion support.

## Core experiences

- Lock screen: large clock, concise date, notification preview, and discreet unlock affordance.
- Home: custom launcher grid, elegant widgets, dock, and a clean search entry point.
- App library: searchable, categorized application list.
- Quick settings: focused toggles, brightness and volume controls, and compact connectivity status.
- Notifications: grouped, readable, and easy to manage.
- Settings: consistent navigation, search, and clear device information.
- Installer: standard Android package installation and security warnings for apps from outside the store.

## Design constraints

- Do not imitate Apple's exact layouts, icons, names, or proprietary visual assets.
- Do not replace Android security prompts with misleading custom prompts.
- Keep the system usable in both dark and light modes; monochrome does not mean low contrast.
- Treat the design references as direction only. All KLAY assets must be original.

## Initial design tokens

See `design/tokens.json` for the first color, radius, spacing, and motion values. These are starting values and will be refined against real device screenshots.
