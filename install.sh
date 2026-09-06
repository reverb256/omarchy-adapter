#!/bin/bash
# Omarchy Adapter — Vesktop/Vencord
# Installs the template + hooklette, then deploys the initial theme.
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_THEMED="$HOME/.config/omarchy/themed"
HOME_HOOKS="$HOME/.config/omarchy/hooks/theme-set.d"

echo "[vesktop-adapter] Installing..."

# 1. Install template
mkdir -p "$HOME_THEMED"
cp -f "$PLUGIN_DIR/assets/omarchy/vencord.theme.css.tpl" "$HOME_THEMED/vencord.theme.css.tpl"
echo "[vesktop-adapter] Template installed → $HOME_THEMED/vencord.theme.css.tpl"

# 2. Install hooklette
mkdir -p "$HOME_HOOKS"
cp -f "$PLUGIN_DIR/hooks/theme-set.d/10-vesktop.sh" "$HOME_HOOKS/10-vesktop.sh"
chmod +x "$HOME_HOOKS/10-vesktop.sh"
echo "[vesktop-adapter] Hooklette installed → $HOME_HOOKS/10-vesktop.sh"

# 3. Render + deploy via full theme-set cycle (not omarchy-theme-set-templates
#    standalone — that requires next-theme/ staging dir that only omarchy-theme-set creates)
CURRENT_THEME="$(cat ~/.local/state/omarchy/current/theme.name 2>/dev/null || echo "Ethereal")"
omarchy theme set "$CURRENT_THEME" 2>&1 || {
    echo "[vesktop-adapter] Initial theme set failed — running hook directly"
    "$HOME_HOOKS/10-vesktop.sh"
}

echo "[vesktop-adapter] Done. Enable the theme in Vesktop → Settings → Vencord → Themes."
