# Omarchy Adapter

Adapts Omarchy themes to Discord/Vencord clients and hardware RGB lighting.

## What it does

1. **Discord theming**: Fetches the latest [base16-discord v0.1.8](https://github.com/imbypass/base16-discord) CSS (which supports Discord's 2025/2026 refresh), inlines it with your active Omarchy theme's colors, and deploys to all Vencord-based clients.

2. **Hardware RGB**: Applies your Omarchy theme colors to RGB devices via OpenRGB, integrating with the [OmaRGB plugin](https://github.com/ilkaydnc/omargb) bridge.

## Requirements

- **Omarchy Quattro** (Omarchy 4.0.0+ on Linux)
- **Vesktop** or any Vencord-compatible client (Vesktop recommended)
- **curl** — for fetching upstream base16-discord CSS
- **OpenRGB** — optional, only needed for hardware RGB integration
  - Install: `sudo pacman -S openrgb` (Omarchy) or `sudo apt install openrgb`
  - The OpenRGB SDK server must be running: `openrgb --server`
- **OmaRGB bridge** (`io.github.ilkaydnc.omargb`) — optional, for seamless Omarchy↔OpenRGB integration
  - Install via `omarchy plugin add io.github.ilkaydnc.omargb`
- **`awk`** — standard coreutils, used for color extraction from `colors.toml`

## Installation

```bash
omarchy plugin add https://github.com/reverb256/omarchy-adapter.git --enable
```

Or install from the Omarchy Plugin Marketplace (when approved).

After installation, enable the theme in Vesktop:
1. Open Vesktop → Settings → Vencord → Themes
2. Enable `vencord.theme.css`

## RGB Modes

The RGB hook supports three modes, controlled by `~/.config/omarchy/rgb-mode`:

```bash
# Cycle modes: static → breathing → spectrum → static...
omarchy-rgb-mode

# Set a specific mode
echo "breathing" > ~/.config/omarchy/rgb-mode
```

| Mode | Description |
|------|-------------|
| `static` (default) | Solid accent color on boards/GPU/chipset, foreground on peripherals |
| `breathing` | Breathing animation between accent and foreground colors |
| `spectrum` | Spectrum cycle / color shift (closest to music-reactive) |

### Color mapping

| Token | Omarchy role | Discord usage |
|-------|-------------|---------------|
| `--base00` | darker_background | Page background |
| `--base05` | foreground | Normal text |
| `--base07` | bright_foreground | Headers, bright text |
| `--base0D` | blue (accent) | Brand, links, buttons |

## Supported devices (8)

Via OpenRGB:
- MSI motherboard (accent)
- EVGA GPU (accent)
- Corsair Node Pro LED strips (foreground)
- Corsair H115i cooler (foreground)
- Razer Naga Pro wireless + wired (foreground)
- ENE DRAM channels (accent)

## Architecture

- **`assets/omarchy/vencord.theme.css.tpl`** — 87-line template using `{{ }}` variables, `@import` + `:root` + `.theme-dark` override
- **`hooks/theme-set.d/10-vesktop.sh`** — Caches upstream base16-discord, inlines, deploys to all clients
- **`hooks/theme-set.d/11-rgb.sh`** — Applies theme colors to RGB devices via OpenRGB/OmaRGB bridge
- **`bin/omarchy-rgb-mode`** — Toggle command for cycling RGB modes
- **`Service.qml`** — Runs `install.sh` on shell start (auto-repair)
- **`install.sh`** — Installs all components

## How theme colors flow to Discord

1. User runs `omarchy theme set <theme>` (e.g., Ethereal)
2. Omarchy renders `colors.toml` with the theme's palette
3. Template `vencord.theme.css.tpl` renders with `{{ }}` → `:root { --color00..15 }`
4. `10-vesktop.sh` fetches `base16-discord v0.1.8` from GitHub Pages (cached 7 days)
5. Hook inlines: `cache + template → 626-line vencord.theme.css`
6. `:root { --colorXX }` overrides upstream `color-mix()` derivations
7. `.theme-dark { --text-normal: var(--color05) !important }` fixes semantic tokens

## License

MIT — see [LICENSE](LICENSE).

## Removing

To uninstall:

```bash
omarchy plugin remove io.github.reverb256.omarchy-adapter
```

What remains after removal:
- **Kept**: None. The plugin writes no state outside the config paths it manages and does not register keyring entries, systemd units, or sudoers rules.
- **Removed with the plugin**: the `10-vesktop.sh` and `11-rgb.sh` theme hooks from `~/.config/omarchy/hooks/theme-set.d/`, the template from `~/.config/omarchy/themed/`, and the `omarchy-rgb-mode` command from `~/.local/bin`.
- **Not auto-removed**: the deployed `vencord.theme.css` in your Vencord client directories (`~/.config/vesktop/themes/`, etc.). Remove it there if you no longer want the theme applied.
- **Persists**: `~/.config/omarchy/rgb-mode` (your RGB mode choice) is left in place. The upstream base16-discord CSS cache in `~/.local/state/omarchy/current/theme/` is removed by Omarchy's own theme-state cleanup.