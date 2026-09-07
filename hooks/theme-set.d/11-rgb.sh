#!/bin/bash
# Quattro-native hardware RGB adapter hook
# Applies the active Omarchy theme colors to RGB devices via OpenRGB.
# Runs on every `omarchy theme set` via theme-set.d/.
#
# Devices mapped:
#   0: ENE DRAM (channel 1)         → accent
#   1: ENE DRAM (channel 2)         → accent
#   2: EVGA RTX 3090                → accent
#   3: Razer Naga Pro (wireless)    → foreground
#   4: MSI Tomahawk motherboard     → accent
#   5: Corsair Lighting Node Pro    → foreground
#   6: Razer Naga Pro (wired)       → foreground
#   7: Corsair H115i cooler         → foreground
#
# Static solid color: accent (blue) on boards/GPU/strips, foreground (warm) on peripherals.

set -euo pipefail

THEME_DIR="$HOME/.local/state/omarchy/current/theme"
COLORS_FILE="$THEME_DIR/colors.toml"

if [[ ! -f "$COLORS_FILE" ]]; then
    exit 0
fi

# --- Extract color from colors.toml ---
extract_color() {
    local key="$1"
    awk -v k="$key" '$1==k&&/=/{
        if(match($0,/#([0-9a-fA-F]{6})/)){
            print substr($0,RSTART+1,6)
            exit
        }
    }' "$COLORS_FILE"
}

# --- Map Omarchy semantic colors to RGB roles ---
# accent = --brand-500 (blue, used for board/GPU/chipset)
# foreground = --color05 (warm, used for peripherals/cooler/LED strips)
ACCENT=$(extract_color "blue")
FOREGROUND=$(extract_color "foreground")

# Fallbacks
[[ -z "$ACCENT" ]] && ACCENT="$(extract_color "color13")"
[[ -z "$FOREGROUND" ]] && FOREGROUND="$(extract_color "color05")"

# Fallback to defaults if still empty
[[ -z "$ACCENT" ]] && ACCENT="7d82d9"
[[ -z "$FOREGROUND" ]] && FOREGROUND="ffcead"

# --- Check if OpenRGB is available ---
if ! command -v openrgb &>/dev/null; then
    exit 0
fi

echo "[rgb-adapter] Applying theme colors: accent=#[${ACCENT}] foreground=#[${FOREGROUND}]"

# --- Apply colors per device ---
# Device-specific mode: use "static" where available, "direct" as fallback.
# GPU device 2 supports: Direct (not Static)
# H115i device 7 supports: Direct (not Static)

# MSI Motherboard (device 4) — accent
openrgb --device 4 --mode static --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] MSI motherboard → accent" || true

# EVGA GPU (device 2) — accent (uses 'direct' mode)
openrgb --device 2 --mode direct --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] EVGA GPU → accent" || true

# Corsair Lighting Node Pro (device 5) — foreground
openrgb --device 5 --mode static --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Corsair Node Pro → foreground" || true

# Corsair H115i Cooler (device 7) — foreground (uses 'direct' mode)
openrgb --device 7 --mode direct --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Corsair H115i → foreground" || true

# Razer Naga Pro wireless (device 3) — foreground
openrgb --device 3 --mode static --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Razer Naga Pro (wireless) → foreground" || true

# Razer Naga Pro wired (device 6) — foreground
openrgb --device 6 --mode static --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Razer Naga Pro (wired) → foreground" || true

# ENE DRAM channels (devices 0,1) — accent
openrgb --device 0 --mode static --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] ENE DRAM (ch1) → accent" || true
openrgb --device 1 --mode static --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] ENE DRAM (ch2) → accent" || true

echo "[rgb-adapter] Done."