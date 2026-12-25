#!/usr/bin/env bash
# Theme selector — opens a fuzzel menu for bundled themes and their wallpaper backgrounds.
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEMES_DIR="$SCRIPT_DIR/themes"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
CONFIG_JSON="$XDG_CONFIG_HOME/illogical-impulse/config.json"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/theme-switcher"
STATE_FILE="$STATE_DIR/current"

if ! command -v fuzzel >/dev/null 2>&1; then
    notify-send -a "Theme selector" "fuzzel is required" "Install fuzzel to use the theme selector." >/dev/null 2>&1 || true
    exit 1
fi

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

declare -A label_to_key=()
labels=()

while IFS= read -r id || [[ -n "$id" ]]; do
    [[ -z "$id" || "$id" == \#* ]] && continue
    conf="$THEMES_DIR/$id/theme.conf"
    [[ -f "$conf" ]] || continue
    name="$(read_field "$conf" name "$id")"
    icon="$(read_field "$conf" icon "")"
    wallpapers="$THEMES_DIR/$id/wallpapers.list"

    if [[ -f "$wallpapers" ]]; then
        while IFS='|' read -r wid wall_label wall_rel || [[ -n "$wid" ]]; do
            [[ -n "$wid" ]] || continue
            [[ "$wid" == \#* ]] && continue
            rel="${wall_rel#./}"
            dest="$HOME/$rel"
            label="${icon:+$icon }$name — $wall_label"
            if [[ "$id" == "$current_theme" && "$dest" == "$current_wallpaper" ]]; then
                label+="  (current)"
            fi
            label_to_key["$label"]="$id|$wid"
            labels+=("$label")
        done < "$wallpapers"
    else
        label="${icon:+$icon }$name"
        if [[ "$id" == "$current_theme" && "$current_wallpaper" == */quickshell/*/assets/images/default_wallpaper.png ]]; then
            label+="  (current)"
        fi
        label_to_key["$label"]="$id|default"
        labels+=("$label")
    fi
done < "$SCRIPT_DIR/themes.list"

if ((${#labels[@]} == 0)); then
    notify-send -a "Theme selector" "No themes found" "No bundled themes were found in $THEMES_DIR." >/dev/null 2>&1 || true
    exit 1
fi

choice="$(printf '%s\n' "${labels[@]}" | fuzzel --dmenu --prompt="Theme selector  " --placeholder="Choose a theme & wallpaper" --lines="${#labels[@]}" --minimal-lines)" || exit 0
[[ -z "$choice" ]] && exit 0

key="${label_to_key[$choice]:-}"
[[ -z "$key" ]] && exit 0
theme_id="${key%%|*}"
wallpaper_id="${key#*|}"

exec "$SCRIPT_DIR/apply-theme.sh" "$theme_id" "$wallpaper_id"
