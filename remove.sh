#!/bin/bash
# Omarchy Adapter — uninstall script
# Cleans up the out-of-band files installed by install.sh.
# Run this AFTER `omarchy plugin remove io.github.reverb256.omarchy-adapter`
# to fully clean the system.

set -euo pipefail

PLUGIN_DIR="$HOME/.config/omarchy/plugins/io.github.reverb256.omarchy-adapter"
HOME_THEMED="$HOME/.config/omarchy/themed"
HOME_HOOKS="$HOME/.config/omarchy/hooks/theme-set.d"
HOME_BIN="$HOME/.local/bin"

echo "[omarchy-adapter] Uninstalling out-of-band files..."

# 1. Remove Vencord template
rm -f "$HOME_THEMED/vencord.theme.css.tpl"
echo "  • Removed $HOME_THEMED/vencord.theme.css.tpl"

# 2. Remove theme-set hooks
rm -f "$HOME_HOOKS/10-vesktop.sh"
rm -f "$HOME_HOOKS/11-rgb.sh"
echo "  • Removed hooks from $HOME_HOOKS/"

# 3. Remove RGB toggle command
rm -f "$HOME_BIN/omarchy-rgb-mode"
echo "  • Removed $HOME_BIN/omarchy-rgb-mode"

echo "[omarchy-adapter] Done."
echo "Note: The plugin itself was removed by 'omarchy plugin remove'."
echo "This script only cleans the out-of-band files that live outside the plugin dir."