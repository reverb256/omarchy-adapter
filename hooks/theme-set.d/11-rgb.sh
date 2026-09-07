#!/bin/bash
# Quattro-native hardware RGB adapter hook
# Applies the active Omarchy theme colors to RGB devices via OpenRGB.
# Runs on every `omarchy theme set` via theme-set.d/.
#
# Integrates with OmaRGB (io.github.ilkaydnc.omargb) by using its bridge
# script to talk to the running OpenRGB SDK server, avoiding race conditions
# from spawning separate openrgb CLI instances.
#
# Supports three modes (configurable via ~/.config/omarchy/rgb-mode):
#   - "static" (default): Solid accent/foreground colors matching the theme
#   - "breathing": Breathing animation between accent and foreground
#   - "spectrum": Spectrum cycle mode (music-reactive feel)
#
# Device mode indices (verified via openrgb_bridge --once):
#   Dev 0 (ENE DRAM ch1):     2=Static, 3=Breathing, 5=Spectrum Cycle
#   Dev 1 (ENE DRAM ch2):     2=Static, 3=Breathing, 5=Spectrum Cycle
#   Dev 2 (EVGA RTX 3090):    1=Direct, 2=Breathing, 3=Spectrum Cycle
#   Dev 3 (Razer Naga W/Bl):  2=Static, 3=Breathing, 4=Spectrum Cycle
#   Dev 4 (MSI Tomahawk):     1=Static, 2=Breathing, 5=Spectrum Cycle
#   Dev 5 (Corsair Node Pro): 5=Static, 3=Pulsing(≈breathing), 2=Color Shift
#   Dev 6 (Razer Naga wired): 2=Static, 3=Breathing, 4=Spectrum Cycle
#   Dev 7 (Corsair H115i):    0=Direct, 1=Blinking, 3=Pulsing

set -euo pipefail

THEME_DIR="$HOME/.local/state/omarchy/current/theme"
COLORS_FILE="$THEME_DIR/colors.toml"
MODE_FILE="$HOME/.config/omarchy/rgb-mode"
OMARGB_BRIDGE="$HOME/.config/omarchy/plugins/io.github.ilkaydnc.omargb/bridge/openrgb_bridge.py"

# --- Determine RGB mode ---
RGB_MODE="static"
if [[ -f "$MODE_FILE" ]]; then
    RGB_MODE=$(cat "$MODE_FILE" | tr '[:upper:]' '[:lower:]' | xargs)
fi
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

ACCENT=$(extract_color "blue")
FOREGROUND=$(extract_color "foreground")
[[ -z "$ACCENT" ]] && ACCENT="$(extract_color "color13")"
[[ -z "$FOREGROUND" ]] && FOREGROUND="$(extract_color "color05")"
[[ -z "$ACCENT" ]] && ACCENT="7d82d9"
[[ -z "$FOREGROUND" ]] && FOREGROUND="ffcead"

# --- Determine interface ---
# Preferred: OmaRGB bridge (talks to existing OpenRGB SDK server)
# Fallback: openrgb CLI (spawns its own connection)
use_bridge="false"
if [[ -f "$OMARGB_BRIDGE" ]] && command -v python3 &>/dev/null; then
    # Verify the bridge can connect
    if python3 "$OMARGB_BRIDGE" --once 2>/dev/null | grep -q '"connected": true'; then
        use_bridge="true"
    fi
elif command -v openrgb &>/dev/null; then
    use_bridge="false"
else
    echo "[rgb-adapter] No OpenRGB available — skipping."
    exit 0
fi

echo "[rgb-adapter] Mode: $RGB_MODE | accent=#[${ACCENT}] foreground=#[${FOREGROUND}]"

# --- Command dispatch ---
if [[ "$use_bridge" == "true" ]]; then
    # Send command via OmaRGB bridge, suppress output on success
    send_cmd() {
        local cmd="$1"
        python3 "$OMARGB_BRIDGE" --once --cmd "$cmd" 2>/dev/null | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    results = d.get('results', [])
    for r in results:
        if not r.get('ok', True):
            print(f'ERROR: {r.get(\"error\", \"unknown\")}', file=sys.stderr)
except:
    pass
" 2>/dev/null
    }
    set_static() {
        local dev="$1"; local color="$2"
        send_cmd "{\"op\":\"set_color\",\"device\":${dev},\"color\":\"#${color}\"}"
    }
    set_breathing() {
        local dev="$1"; local color="$2"; local mode_idx="$3"
        # Set mode first (which enables breathing), then set color
        send_cmd "{\"op\":\"set_mode\",\"device\":${dev},\"mode\":${mode_idx},\"color\":\"#${color}\"}"
    }
    set_spectrum() {
        local dev="$1"; local mode_idx="$2"
        send_cmd "{\"op\":\"set_mode\",\"device\":${dev},\"mode\":${mode_idx}}"
    }
elif command -v openrgb &>/dev/null; then
    set_static() {
        local dev="$1"; local color="$2"
        if [[ "$dev" == "2" || "$dev" == "7" ]]; then
            openrgb --device "$dev" --mode direct --color "#${color}" 2>/dev/null
        else
            openrgb --device "$dev" --mode static --color "#${color}" 2>/dev/null
        fi
    }
    set_breathing() {
        local dev="$1"; local color="$2"
        openrgb --device "$dev" --mode breathing --color "#${color}" --speed 50 2>/dev/null
    }
    set_spectrum() {
        local dev="$1"
        openrgb --device "$dev" --mode "Spectrum Cycle" 2>/dev/null
    }
fi

# --- Device-specific mode indices ---
# These map to the actual mode indices from the OpenRGB device enumeration
case "$RGB_MODE" in
    static)
        # Static mode per device
        set_static 4 "$ACCENT" && echo "[rgb-adapter] MSI motherboard → accent (#${ACCENT})" || true
        set_static 2 "$ACCENT" && echo "[rgb-adapter] EVGA GPU → accent (#${ACCENT})" || true
        set_static 0 "$ACCENT" && echo "[rgb-adapter] ENE DRAM (ch1) → accent (#${ACCENT})" || true
        set_static 1 "$ACCENT" && echo "[rgb-adapter] ENE DRAM (ch2) → accent (#${ACCENT})" || true
        set_static 3 "$FOREGROUND" && echo "[rgb-adapter] Razer Naga Pro (wireless) → foreground (#${FOREGROUND})" || true
        set_static 5 "$FOREGROUND" && echo "[rgb-adapter] Corsair Node Pro → foreground (#${FOREGROUND})" || true
        set_static 6 "$FOREGROUND" && echo "[rgb-adapter] Razer Naga Pro (wired) → foreground (#${FOREGROUND})" || true
        set_static 7 "$FOREGROUND" && echo "[rgb-adapter] Corsair H115i → foreground (#${FOREGROUND})" || true
        ;;

    breathing)
        # Breathing mode: accent↔foreground on accent devices, foreground↔accent on peripherals
        # MSI mobo: mode 2=Static, we use 'breathing' = mode index 2
        set_breathing 4 "$ACCENT" 2 && echo "[rgb-adapter] MSI motherboard → breathing (accent)" || true
        # GPU: mode 1=Direct, mode 2=Breathing
        set_breathing 2 "$ACCENT" 2 && echo "[rgb-adapter] EVGA GPU → breathing (accent)" || true
        # ENE DRAM: mode 3=Breathing
        set_breathing 0 "$ACCENT" 3 && echo "[rgb-adapter] ENE DRAM (ch1) → breathing (accent)" || true
        set_breathing 1 "$ACCENT" 3 && echo "[rgb-adapter] ENE DRAM (ch2) → breathing (accent)" || true
        # Razer mice: mode 3=Breathing
        set_breathing 3 "$FOREGROUND" 3 && echo "[rgb-adapter] Razer Naga Pro (wireless) → breathing" || true
        # Corsair Node Pro: mode 2=Color Shift (closest to breathing with theme color)
        set_breathing 5 "$FOREGROUND" 2 && echo "[rgb-adapter] Corsair Node Pro → breathing" || true
        set_breathing 6 "$FOREGROUND" 3 && echo "[rgb-adapter] Razer Naga Pro (wired) → breathing" || true
        # H115i: mode 1=Blinking, mode 3=Pulsing (closest to breathing)
        set_breathing 7 "$FOREGROUND" 3 && echo "[rgb-adapter] Corsair H115i → breathing" || true
        ;;

    spectrum)
        # Spectrum cycle per device (different mode indices)
        # ENE DRAM: mode 5=Spectrum Cycle
        set_spectrum 0 5 && echo "[rgb-adapter] ENE DRAM (ch1) → spectrum cycle" || true
        set_spectrum 1 5 && echo "[rgb-adapter] ENE DRAM (ch2) → spectrum cycle" || true
        # GPU: mode 3=Spectrum Cycle
        set_spectrum 2 3 && echo "[rgb-adapter] EVGA GPU → spectrum cycle" || true
        # Razer mice: mode 4=Spectrum Cycle
        set_spectrum 3 4 && echo "[rgb-adapter] Razer Naga Pro (wireless) → spectrum cycle" || true
        set_spectrum 6 4 && echo "[rgb-adapter] Razer Naga Pro (wired) → spectrum cycle" || true
        # MSI mobo: mode 5=Spectrum Cycle
        set_spectrum 4 5 && echo "[rgb-adapter] MSI motherboard → spectrum cycle" || true
        # Corsair Node Pro: mode 2=Color Shift
        set_spectrum 5 2 && echo "[rgb-adapter] Corsair Node Pro → color shift" || true
        # H115i: mode 2=Color Shift
        set_spectrum 7 2 && echo "[rgb-adapter] Corsair H115i → color shift" || true
        ;;
esac

echo "[rgb-adapter] Done."