# Configuration: Omarchy Adapter

English. Version francaise: [CONFIGURATION.fr.md](CONFIGURATION.fr.md).

## What is configurable today

This is a service plugin (`kinds: ["service"]`, entry point `service`:
`Service.qml`). It has no bar widget, so it has no verified
`barWidget.defaults` or `barWidget.schema` surface. Do not add invented
manifest settings keys: the host settings shape for a service-only plugin
was not verified against an installed shell when this document was
written. Configuration today is the files and commands below.

| Setting | Where | Values | Default |
|---|---|---|---|
| RGB mode | `~/.config/omarchy/rgb-mode` (plain text, one word) | `static`, `breathing`, `spectrum` | `static` when the file is absent |
| Theme source | The active Omarchy theme, rendered by Omarchy itself | Any installed theme | Current theme |
| Discord target clients | Detected Vencord-based client config directories | Vesktop and compatible clients found on the machine | All detected clients |
| Hardware RGB | OpenRGB plus the optional OmaRGB bridge | Present or absent | Absent means RGB steps are skipped |

Cycle the RGB mode with `omarchy-rgb-mode`, or write one of the three
words above to the mode file. Any other value is unsupported; delete the
file to return to the default.

## Precedence

1. The RGB mode file, when present and valid.
2. The built-in default, `static`.

There are no environment overrides and no secret settings. Nothing in
this plugin needs a token, a password, or a host name. If a future
setting needs a secret, it must live in an owner-only file (mode 0600)
outside `shell.json`, outside the manifest, and outside this repository.

## Example

See [config.example.json](config.example.json). It documents the mode
file and the detected-target behaviour. It is documentation, not a file
the plugin reads: do not copy it into your config directory expecting
the plugin to load it.

## Check your setup

```bash
bash scripts/doctor.sh --check
```

The doctor is read-only. It checks the manifest, the entry point, the
installer and hooks, `curl`, `awk`, the optional `openrgb`, and whether
the RGB mode file holds a supported word. Unknown is reported as
unknown, never as healthy.

## Submission status

Marketplace submission is held. This document does not change that.
