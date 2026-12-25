#!/usr/bin/env bash
# Theme selector — opens a fuzzel menu for the bundled themes.
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEMES_DIR="$SCRIPT_DIR/themes"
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

current="remielle"
if [[ -f "$STATE_FILE" ]]; then
    current="$(<"$STATE_FILE")"
fi

declare -A label_to_id=()
labels=()

while IFS= read -r id || [[ -n "$id" ]]; do
    [[ -z "$id" || "$id" == \#* ]] && continue
    conf="$THEMES_DIR/$id/theme.conf"
    [[ -f "$conf" ]] || continue
    name="$(read_field "$conf" name "$id")"
    icon="$(read_field "$conf" icon "")"
    label="${icon:+$icon }$name"
    if [[ "$id" == "$current" ]]; then
        label+="  (current)"
    fi
    label_to_id["$label"]="$id"
    labels+=("$label")
done < "$SCRIPT_DIR/themes.list"

if ((${#labels[@]} == 0)); then
    notify-send -a "Theme selector" "No themes found" "No bundled themes were found in $THEMES_DIR." >/dev/null 2>&1 || true
    exit 1
fi

choice="$(printf '%s\n' "${labels[@]}" | fuzzel --dmenu --prompt="Theme selector  " --placeholder="Choose a theme" --lines="${#labels[@]}" --minimal-lines)" || exit 0
[[ -z "$choice" ]] && exit 0

theme_id="${label_to_id[$choice]:-}"
[[ -z "$theme_id" ]] && exit 0

exec "$SCRIPT_DIR/apply-theme.sh" "$theme_id"
