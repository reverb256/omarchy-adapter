#!/bin/bash
# Quattro-native hardware RGB adapter hook
# Applies the active Omarchy theme colors to RGB devices via OpenRGB.
# Runs on every `omarchy theme set` via theme-set.d/.
#
# Supports three modes (configurable via ~/.config/omarchy/rgb-mode):
#   - "static" (default): Solid accent/foreground colors matching the theme
#   - "breathing": Breathing animation between accent and foreground
#   - "spectrum": Spectrum cycle mode (devices that support it)
#
# Devices mapped (discovered via OpenRGB device enumeration):
#   0: ENE DRAM (channel 1)         → accent (breathing: accent↔foreground)
#   1: ENE DRAM (channel 2)         → accent (breathing: accent↔foreground)
#   2: EVGA RTX 3090                → accent (breathing: accent↔foreground)
#   3: Razer Naga Pro (wireless)    → foreground (breathing: foreground↔accent)
#   4: MSI Tomahawk motherboard     → accent (breathing: accent↔foreground)
#   5: Corsair Lighting Node Pro    → foreground (breathing: foreground↔accent)
#   6: Razer Naga Pro (wired)       → foreground (breathing: foreground↔accent)
#   7: Corsair H115i cooler         → foreground (breathing: foreground↔accent)

set -euo pipefail

THEME_DIR="$HOME/.local/state/omarchy/current/theme"
COLORS_FILE="$THEME_DIR/colors.toml"
MODE_FILE="$HOME/.config/omarchy/rgb-mode"

# --- Determine RGB mode ---
# Default to "static". User can create rgb-mode file with: static, breathing, spectrum
RGB_MODE="static"
if [[ -f "$MODE_FILE" ]]; then
    RGB_MODE=$(cat "$MODE_FILE" | tr '[:upper:]' '[:lower:]' | xargs)
fi

# --- Validate mode ---
case "$RGB_MODE" in
    static|breathing|spectrum) ;;
    *) RGB_MODE="static" ;;
esac

# --- Load theme colors ---
if [[ ! -f "$COLORS_FILE" ]]; then
    exit 0
fi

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
ACCENT=$(extract_color "blue")
FOREGROUND=$(extract_color "foreground")

# Fallbacks
[[ -z "$ACCENT" ]] && ACCENT="$(extract_color "color13")"
[[ -z "$FOREGROUND" ]] && FOREGROUND="$(extract_color "color05")"

# Fallback to defaults
[[ -z "$ACCENT" ]] && ACCENT="7d82d9"
[[ -z "$FOREGROUND" ]] && FOREGROUND="ffcead"

# --- Check OpenRGB ---
if ! command -v openrgb &>/dev/null; then
    exit 0
fi

echo "[rgb-adapter] Mode: $RGB_MODE | accent=#[${ACCENT}] foreground=#[${FOREGROUND}]"

# --- Device mode maps ---
# Devices 0-1 (ENE DRAM), 2 (GPU), 4 (MSI mobo): support static, breathing, spectrum
# Devices 3,5,6 (Razer mice/Node Pro): support static, breathing, spectrum
# Device 7 (Corsair H115i): only supports direct, blinking, color-shift, pulsing

# Note: OpenRGB CLI doesn't have a spectrum mode flag; spectrum cycle is device-native
# We use "static" for solid, "breathing" for animation, and for spectrum we just
# set the mode name directly

# --- Apply colors per device ---
case "$RGB_MODE" in
    static)
        # MSI Motherboard (device 4) — accent
        openrgb --device 4 --mode static --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] MSI motherboard → accent (static)" || true

        # EVGA GPU (device 2) — accent (uses 'direct' mode)
        openrgb --device 2 --mode direct --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] EVGA GPU → accent (direct)" || true

        # Corsair Lighting Node Pro (device 5) — foreground
        openrgb --device 5 --mode static --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Corsair Node Pro → foreground (static)" || true

        # Corsair H115i Cooler (device 7) — foreground (uses 'direct' mode)
        openrgb --device 7 --mode direct --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Corsair H115i → foreground (direct)" || true

        # Razer Naga Pro wireless (device 3) — foreground
        openrgb --device 3 --mode static --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Razer Naga Pro (wireless) → foreground (static)" || true

        # Razer Naga Pro wired (device 6) — foreground
        openrgb --device 6 --mode static --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Razer Naga Pro (wired) → foreground (static)" || true

        # ENE DRAM channels (devices 0,1) — accent
        openrgb --device 0 --mode static --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] ENE DRAM (ch1) → accent (static)" || true
        openrgb --device 1 --mode static --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] ENE DRAM (ch2) → accent (static)" || true
        ;;

    breathing)
        # Breathing animation: transition between accent and foreground
        # Devices 4,5,3,6,0,1 support "breathing" with two colors
        # Devices 2 (GPU) supports "Color Wave" or "Spectrum Cycle" for animation

        # MSI Motherboard (device 4) — breathing accent↔foreground
        openrgb --device 4 --mode breathing --color "${ACCENT}, ${FOREGROUND}" --speed 50 2>/dev/null && echo "[rgb-adapter] MSI motherboard → breathing (accent↔foreground)" || true

        # EVGA GPU (device 2) — direct with breathing-like (use 'direct' with single color, or spectrum)
        openrgb --device 2 --mode direct --color "${ACCENT}" 2>/dev/null && echo "[rgb-adapter] EVGA GPU → accent (direct, no breathing)" || true

        # Corsair Lighting Node Pro (device 5) — breathing foreground↔accent
        openrgb --device 5 --mode breathing --color "${FOREGROUND}, ${ACCENT}" --speed 50 2>/dev/null && echo "[rgb-adapter] Corsair Node Pro → breathing (foreground↔accent)" || true

        # Corsair H115i Cooler (device 7) — pulsing (closest to breathing)
        openrgb --device 7 --mode direct --color "${FOREGROUND}" 2>/dev/null && echo "[rgb-adapter] Corsair H115i → foreground (direct, pulsing not available)" || true

        # Razer Naga Pro wireless (device 3) — breathing foreground↔accent
        openrgb --device 3 --mode breathing --color "${FOREGROUND}, ${ACCENT}" --speed 50 2>/dev/null && echo "[rgb-adapter] Razer Naga Pro (wireless) → breathing" || true

        # Razer Naga Pro wired (device 6) — breathing foreground↔accent
        openrgb --device 6 --mode breathing --color "${FOREGROUND}, ${ACCENT}" --speed 50 2>/dev/null && echo "[rgb-adapter] Razer Naga Pro (wired) → breathing" || true

        # ENE DRAM channels (devices 0,1) — breathing accent↔foreground
        openrgb --device 0 --mode breathing --color "${ACCENT}, ${FOREGROUND}" --speed 50 2>/dev/null && echo "[rgb-adapter] ENE DRAM (ch1) → breathing" || true
        openrgb --device 1 --mode breathing --color "${ACCENT}, ${FOREGROUND}" --speed 50 2>/dev/null && echo "[rgb-adapter] ENE DRAM (ch2) → breathing" || true
        ;;

    spectrum)
        # Spectrum cycle — devices that support it will show rainbow cycling
        # This is the "music-reactive" feel without actual audio input
        # Devices 0,4 support 'Spectrum Cycle'
        # Devices 3,6 (Razer) support 'Spectrum Cycle'
        # Devices 5 (Corsair Node Pro) supports 'Color Shift' for cycling
        # Devices 2 (GPU) supports 'Spectrum Cycle'
        # Device 7 (Corsair H115i) supports 'Color Shift'

        openrgb --device 0 --mode "Spectrum Cycle" 2>/dev/null && echo "[rgb-adapter] ENE DRAM (ch1) → spectrum cycle" || true
        openrgb --device 1 --mode "Spectrum Cycle" 2>/dev/null && echo "[rgb-adapter] ENE DRAM (ch2) → spectrum cycle" || true
        openrgb --device 2 --mode "Spectrum Cycle" 2>/dev/null && echo "[rgb-adapter] EVGA GPU → spectrum cycle" || true
        openrgb --device 3 --mode "Spectrum Cycle" 2>/dev/null && echo "[rgb-adapter] Razer Naga Pro (wireless) → spectrum cycle" || true
        openrgb --device 4 --mode "Spectrum Cycle" 2>/dev/null && echo "[rgb-adapter] MSI motherboard → spectrum cycle" || true
        openrgb --device 5 --mode "Color Shift" 2>/dev/null && echo "[rgb-adapter] Corsair Node Pro → color shift" || true
        openrgb --device 6 --mode "Spectrum Cycle" 2>/dev/null && echo "[rgb-adapter] Razer Naga Pro (wired) → spectrum cycle" || true
        openrgb --device 7 --mode "Color Shift" 2>/dev/null && echo "[rgb-adapter] Corsair H115i → color shift" || true
        ;;
esac

echo "[rgb-adapter] Done."

# --- Audio-reactive note ---
# For true audio-reactive lighting, OpenRGB SDK mode can be used with
# an external audio processing tool. To enable audio-reactive mode:
#   echo "spectrum" > ~/.config/omarchy/rgb-mode
# (Spectrum cycle is the closest available mode via CLI. True audio-reactive
#  requires OpenRGB --server with an external client sending audio data.)