#!/bin/bash
# Omarchy Adapter — Discord/Vencord + Hardware RGB
# Installs templates, hooks, and the RGB toggle command.
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_THEMED="$HOME/.config/omarchy/themed"
HOME_HOOKS="$HOME/.config/omarchy/hooks/theme-set.d"
HOME_BIN="$HOME/.local/bin"

echo "[omarchy-adapter] Installing..."

# 1. Install Vencord template
mkdir -p "$HOME_THEMED"
cp -f "$PLUGIN_DIR/assets/omarchy/vencord.theme.css.tpl" "$HOME_THEMED/vencord.theme.css.tpl"
echo "[omarchy-adapter] Vencord template → $HOME_THEMED/vencord.theme.css.tpl"

# 2. Install theme-set hooks
mkdir -p "$HOME_HOOKS"
cp -f "$PLUGIN_DIR/hooks/theme-set.d/10-vesktop.sh" "$HOME_HOOKS/10-vesktop.sh"
cp -f "$PLUGIN_DIR/hooks/theme-set.d/11-rgb.sh" "$HOME_HOOKS/11-rgb.sh"
chmod +x "$HOME_HOOKS/10-vesktop.sh" "$HOME_HOOKS/11-rgb.sh"
echo "[omarchy-adapter] Hooks (Vencord + RGB) → $HOME_HOOKS/"

# 3. Install RGB mode toggle command
mkdir -p "$HOME_BIN"
cp -f "$PLUGIN_DIR/bin/omarchy-rgb-mode" "$HOME_BIN/omarchy-rgb-mode"
chmod +x "$HOME_BIN/omarchy-rgb-mode"
echo "[omarchy-adapter] RGB toggle command → $HOME_BIN/omarchy-rgb-mode"

# 3b. Install the audio-reactive party command
cp -f "$PLUGIN_DIR/bin/omarchy-rgb-party" "$HOME_BIN/omarchy-rgb-party"
chmod +x "$HOME_BIN/omarchy-rgb-party"
echo "[omarchy-adapter] Party command → $HOME_BIN/omarchy-rgb-party"

# 4. Render + deploy via full theme-set cycle
CURRENT_THEME="$(cat ~/.local/state/omarchy/current/theme.name 2>/dev/null || echo "Ethereal")"
omarchy theme set "$CURRENT_THEME" 2>&1 || {
    echo "[omarchy-adapter] Initial theme set failed — running hooks directly"
    "$HOME_HOOKS/10-vesktop.sh"
    "$HOME_HOOKS/11-rgb.sh"
}

echo "[omarchy-adapter] Done."
echo "  • Discord: Enable 'vencord.theme.css' in Vesktop Settings → Vencord → Themes"
echo "  • RGB: Run 'omarchy-rgb-mode' to toggle static/breathing/spectrum modes"