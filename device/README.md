# KLAY OS device registry

Every supported target must be listed in `registry.json` using its exact manufacturer, model, and regional/hardware variant. Do not add guessed codenames or claim support based on a marketing family name.

## Status meanings

- `unsupported`: no verified integration.
- `research`: bootloader and source availability are being evaluated.
- `bring-up`: device integration is under active development.
- `experimental`: an image has booted, but hardware or stability testing is incomplete.
- `supported`: boot and core hardware tests have been completed and their evidence is recorded.

A `supported` entry must include a `validation` object with `bootTested: true` and `coreHardwareTested: true`. The repository validator rejects unsupported claims.

Run the validator with:

```bash
python3 scripts/validate-device-registry.py
```

The initial registry is intentionally empty. This is more accurate than publishing a fabricated list of compatible phones. A starter set of explicitly non-buildable examples is available in `device/template/` for future exact-model bring-up.
