#!/bin/bash
# Quattro-native Vesktop/Vencord adapter hook
# Caches upstream base16-discord CSS, inlines the @import, deploys to clients.
# Runs on every `omarchy theme set` via theme-set.d/.
#
# Works for ALL themes:
# - Themes that ship their own vencord.theme.css (e.g. firmitas-utilitas-venustas)
#   have their CSS rendered as-is. Hook inlines the base16-discord cache + theme CSS.
# - Themes without vencord.theme.css get a template-rendered 29-line CSS.

set -euo pipefail

THEME_DIR="$HOME/.local/state/omarchy/current/theme"
RENDERED="$THEME_DIR/vencord.theme.css"
INLINED="$THEME_DIR/vencord.theme.css.inlined"
CACHE="$THEME_DIR/base16-discord.css"
REMOTE="https://imbypass.github.io/base16-discord/omarchy-discord.theme.css"

# 1. Cache the remote base16-discord CSS (fetch if missing, refresh if >7 days stale)
mkdir -p "$THEME_DIR"
if [[ ! -f "$CACHE" ]] || [[ $(find "$CACHE" -mtime +7 2>/dev/null) ]]; then
    echo "[vesktop-adapter] Fetching upstream base16-discord v0.1.8..."
    if ! curl -sfL "$REMOTE" -o "$CACHE"; then
        echo "[vesktop-adapter] WARNING: Failed to fetch base16-discord CSS. Using existing cache."
        [[ -f "$CACHE" ]] || { echo "[vesktop-adapter] ERROR: No cache available. Deploy raw CSS instead."; }
    fi
fi

# 2. Check that the template/theme rendered the CSS
if [[ ! -f "$RENDERED" ]]; then
    echo "[vesktop-adapter] No rendered CSS at $RENDERED — run 'omarchy theme refresh' first."
    exit 0
fi

# 3. Build the inlined CSS
if [[ -f "$CACHE" ]]; then
    # Inlined mode: cache provides Discord token mappings (!important),
    # rendered CSS provides :root { --color00-15 } that overrides color-mix
    {
        cat "$CACHE"
        echo
        cat "$RENDERED"
    } > "$INLINED"
    DEPLOY_FILE="$INLINED"
else
    # No cache available: deploy the rendered CSS as-is (relies on @import)
    DEPLOY_FILE="$RENDERED"
fi

# 4. Deploy to all Vencord client directories
declare -a TARGETS=(
    "$HOME/.config/vesktop/themes"
    "$HOME/.config/Vencord/themes"
    "$HOME/.config/Equicord/themes"
    "$HOME/.config/equibop/themes"
    "$HOME/.var/app/dev.vencord.Vesktop/config/vesktop/themes"
    "$HOME/.var/app/io.github.equicord.equibop/config/equibop/themes"
    "/var/lib/flatpak/app/dev.vencord.Vesktop/current/active/files/share/vesktop/themes"
    "/var/lib/flatpak/app/io.github.equicord.equibop/current/active/files/share/equibop/themes"
)

for target_dir in "${TARGETS[@]}"; do
    if [[ -d "$target_dir" ]]; then
        # Remove any existing symlink, then copy
        rm -f "$target_dir/vencord.theme.css"
        cp -f "$DEPLOY_FILE" "$target_dir/vencord.theme.css"
        # Touch all theme files so Vencord notices the change
        for f in "$target_dir"/*; do
            [[ -f "$f" ]] && touch "$f"
        done
        echo "[vesktop-adapter] Deployed to $target_dir"
    fi
done

echo "[vesktop-adapter] Done. Inlined with upstream base16-discord v0.1.8."
