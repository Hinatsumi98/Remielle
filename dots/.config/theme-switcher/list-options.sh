#!/usr/bin/env bash
# Emit the bundled theme background options as JSON for the Quickshell selector.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEMES_DIR="$SCRIPT_DIR/themes"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_FILE="$XDG_STATE_HOME/theme-switcher/current"
CONFIG_JSON="$XDG_CONFIG_HOME/illogical-impulse/config.json"

read_field() {
    local file="$1" key="$2" default="${3:-}"
    local line k v
    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ -z "$line" || "$line" == \#* ]] && continue
        k="${line%%=*}"
        v="${line#*=}"
        if [[ "$k" == "$key" ]]; then
            printf '%s' "$v"
            return 0
        fi
    done < "$file"
    printf '%s' "$default"
}

current_theme="remielle"
if [[ -f "$STATE_FILE" ]]; then
    saved_theme="$(<"$STATE_FILE")"
    [[ -n "$saved_theme" ]] && current_theme="$saved_theme"
fi

current_wallpaper=""
if [[ -f "$CONFIG_JSON" ]] && command -v jq >/dev/null 2>&1; then
    current_wallpaper="$(jq -r '.background.wallpaperPath // ""' "$CONFIG_JSON" 2>/dev/null || true)"
fi

emit_option() {
    local theme_id="$1" wallpaper_id="$2" theme_name="$3" icon="$4" bar_icon="$5" wallpaper_label="$6" wallpaper_rel="$7"
    local source_path="$THEMES_DIR/$theme_id/files/$wallpaper_rel"
    local target_path="$HOME/$wallpaper_rel"
    local active=false
    if [[ "$theme_id" == "$current_theme" && "$target_path" == "$current_wallpaper" ]]; then
        active=true
    fi
    jq -cn \
        --arg themeId "$theme_id" \
        --arg wallpaperId "$wallpaper_id" \
        --arg themeName "$theme_name" \
        --arg icon "$icon" \
        --arg barIcon "$bar_icon" \
        --arg wallpaperLabel "$wallpaper_label" \
        --arg sourcePath "$source_path" \
        --arg targetPath "$target_path" \
        --argjson active "$active" \
        '{themeId: $themeId, wallpaperId: $wallpaperId, themeName: $themeName, icon: $icon, barIcon: $barIcon, wallpaperLabel: $wallpaperLabel, sourcePath: $sourcePath, targetPath: $targetPath, active: $active}'
}

{
    while IFS= read -r id || [[ -n "$id" ]]; do
        [[ -z "$id" || "$id" == \#* ]] && continue
        conf="$THEMES_DIR/$id/theme.conf"
        [[ -f "$conf" ]] || continue
        name="$(read_field "$conf" name "$id")"
        icon="$(read_field "$conf" icon "")"
        bar_icon="$(read_field "$conf" bar_icon "$id")"
        wallpapers="$THEMES_DIR/$id/wallpapers.list"

        if [[ -f "$wallpapers" ]]; then
            while IFS='|' read -r wid wall_label wall_rel || [[ -n "${wid:-}" ]]; do
                [[ -n "${wid:-}" ]] || continue
                [[ "$wid" == \#* ]] && continue
                rel="${wall_rel#./}"
                emit_option "$id" "$wid" "$name" "$icon" "$bar_icon" "$wall_label" "$rel"
            done < "$wallpapers"
        else
            emit_option "$id" "default" "$name" "$icon" "$bar_icon" "Default background" ".config/quickshell/ii/assets/images/default_wallpaper.png"
        fi
    done < "$SCRIPT_DIR/themes.list"
} | jq -s .
