---
name: omarchy-adapter
description: Use when working on the Omarchy Adapter plugin (io.github.reverb256.omarchy-adapter): manifest, Service.qml, theme hooks, Vencord or Vesktop theming, OpenRGB modes, install, validate, configuration, or troubleshooting.
license: MIT
---

# Omarchy Adapter plugin

## Ground truth

The installed Omarchy shell wins over this skill. Check
`/usr/share/omarchy/shell/` on the target machine before trusting any
manifest or settings claim here, including this file.

## Shape

- Service plugin only: `kinds: ["service"]`, entry point key `service`,
  file `Service.qml`. Entry point keys are camelCase in host examples
  (`barWidget`, `panel`, `service`); kinds stay hyphenated
  (`bar-widget`, `service`).
- No bar widget means no verified `barWidget.defaults` or
  `barWidget.schema`. Never invent a service settings shape. Document
  file-based configuration instead, see `docs/CONFIGURATION.md`.
- The installer is run by the user, never automatically on enable.
  Keep activation read-only.

## Configuration rules

- RGB mode is one word (`static`, `breathing`, `spectrum`) in
  `~/.config/omarchy/rgb-mode`; absent means `static`.
- No secrets, no host names, no personal paths in defaults, examples,
  or docs. Targets are detected, never hardcoded to one machine.
- Optional dependencies (OpenRGB, OmaRGB bridge) degrade to skipped,
  reported as unknown or absent, never as healthy.

## Validate

```bash
bash scripts/doctor.sh --check
omarchy plugin validate ~/.config/omarchy/plugins/io.github.reverb256.omarchy-adapter
```

## Stop conditions

- Marketplace submission is held until the owner lifts it by name.
- Do not merge with unknown or unreadable checks.
- Do not add network calls, sudo, or install hooks without naming them
  in the README and the configuration document first.

