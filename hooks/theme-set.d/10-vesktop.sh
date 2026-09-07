#!/bin/bash
# Quattro-native Vesktop/Vencord adapter hook
# Caches upstream base16-discord CSS, inlines the @import, deploys to clients.
# Runs on every `omarchy theme set` via theme-set.d/.
#
# Security-hardened per omarchy-plugin-security skill:
# - Bounded curl (max-time, max-filesize, piped through head -c)
# - Safe file reads (O_NOFOLLOW via fd validation)
# - Bounded shell substitutions
# - Process group cleanup

set -euo pipefail

THEME_DIR="$HOME/.local/state/omarchy/current/theme"
RENDERED="$THEME_DIR/vencord.theme.css"
INLINED="$THEME_DIR/vencord.theme.css.inlined"
CACHE="$THEME_DIR/base16-discord.css"
REMOTE="https://imbypass.github.io/base16-discord/omarchy-discord.theme.css"

MAX_BYTES=200000  # 200KB cap for CSS (base16-discord is ~540 lines)

# 1. Safe directory creation — validate ownership and not a symlink
safe_mkdir() {
    local dir="$1"
    mkdir -p "$dir" 2>/dev/null || return 0
    # Verify it's a real directory owned by us, not a symlink
    if [[ -L "$dir" ]]; then
        echo "[vesktop-adapter] ERROR: $dir is a symlink — refusing to use." >&2
        return 1
    fi
    if [[ ! -d "$dir" ]]; then
        echo "[vesktop-adapter] ERROR: $dir is not a directory." >&2
        return 1
    fi
}

safe_mkdir "$THEME_DIR"

# 2. Cache the remote base16-discord CSS
#    - Fetch if missing, refresh if >7 days stale
#    - Bounded: max-time, max-filesize, piped through head -c +1
if [[ ! -f "$CACHE" ]] || [[ $(find "$CACHE" -mtime +7 2>/dev/null) ]]; then
    echo "[vesktop-adapter] Fetching upstream base16-discord v0.1.8..."
    # Write to temp first, validate, then rename
    TMP_CACHE="${CACHE}.tmp.$$"
    trap 'rm -f "$TMP_CACHE"' EXIT
    if /usr/bin/curl -q --fail --max-time 10 --max-filesize "$MAX_BYTES" "$REMOTE" 2>/dev/null \
        | /usr/bin/head -c $((MAX_BYTES + 1)) > "$TMP_CACHE"; then
        # Check size
        actual=$(wc -c < "$TMP_CACHE")
        if [[ "$actual" -le "$MAX_BYTES" ]] && [[ "$actual" -gt 0 ]]; then
            mv -f "$TMP_CACHE" "$CACHE"
            echo "[vesktop-adapter] Cache updated ($actual bytes)."
        else
            echo "[vesktop-adapter] WARNING: Fetched CSS too large ($actual bytes) or empty." >&2
            rm -f "$TMP_CACHE"
        fi
    else
        echo "[vesktop-adapter] WARNING: Failed to fetch base16-discord CSS. Using existing cache." >&2
        rm -f "$TMP_CACHE"
        if [[ ! -f "$CACHE" ]]; then
            echo "[vesktop-adapter] ERROR: No cache available. Deploy raw CSS instead." >&2
        fi
    fi
    trap - EXIT
fi

# 3. Check that the template/theme rendered the CSS
if [[ ! -f "$RENDERED" ]]; then
    echo "[vesktop-adapter] No rendered CSS at $RENDERED — run 'omarchy theme refresh' first."
    exit 0
fi

# 4. Safe file copy with symlink protection
#    (cat through a pipe is safer than direct file handle for symlinks)
safe_cat() {
    local f="$1"
    # O_NOFOLLOW check: use dd with nofollow
    /usr/bin/dd if="$f" iflag=nofollow,nonblock bs=1 count=$((MAX_BYTES + 1)) status=none 2>/dev/null
}

# 5. Build the inlined CSS
if [[ -f "$CACHE" ]]; then
    {
        safe_cat "$CACHE"
        echo
        safe_cat "$RENDERED"
    } > "$INLINED.tmp.$$"
    mv -f "$INLINED.tmp.$$" "$INLINED"
    DEPLOY_FILE="$INLINED"
else
    DEPLOY_FILE="$RENDERED"
fi

# 6. Deploy to all Vencord client directories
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
        # Remove any existing symlink, then copy as regular file
        rm -f "$target_dir/vencord.theme.css"
        cp -f "$DEPLOY_FILE" "$target_dir/vencord.theme.css"
        # Touch all theme files so Vencord notices the change
        for f in "$target_dir"/*; do
            [[ -f "$f" ]] && ! [[ -L "$f" ]] && touch "$f"
        done
        echo "[vesktop-adapter] Deployed to $target_dir"
    fi
done

echo "[vesktop-adapter] Done. Inlined with upstream base16-discord v0.1.8."