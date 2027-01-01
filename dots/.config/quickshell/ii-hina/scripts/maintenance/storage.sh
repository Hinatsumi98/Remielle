#!/usr/bin/env bash
# What takes up space, as JSON, and clearing the caches that are safe to clear.
# Usage: storage.sh list
#        storage.sh clear <images|thumbnails|backups>
set -uo pipefail
cache="${XDG_CACHE_HOME:-$HOME/.cache}"
state="$HOME/.local/state/ii-hina"
pictures="$(xdg-user-dir PICTURES 2>/dev/null)"
[[ -n "$pictures" && "$pictures" != "$HOME" ]] || pictures="$HOME/Pictures"

size() { [[ -d "$1" ]] && du -sb -- "$1" 2>/dev/null | cut -f 1 || echo 0; }
entry() { jq -cn --arg id "$1" --arg name "$2" --arg path "$3" --argjson size "$(size "$3")" --argjson clearable "$4" \
    '{id: $id, name: $name, path: $path, size: $size, clearable: $clearable}'; }

case "${1:-}" in
    list)
        read -r total free < <(df -B1 --output=size,avail "$HOME" | tail -1)
        {
            entry images "Cached covers and previews" "$cache/quickshell/media" true
            entry thumbnails "Thumbnails" "$cache/thumbnails" true
            entry backups "Files replaced by updates" "$state/update-backups" true
            entry wallpapers "ii-hina wallpapers" "$pictures/ii-hina" false
            entry danbooru "Danbooru downloads" "$pictures/Danbooru" false
            entry screenshots "Screenshots" "$pictures/Screenshots" false
            entry trash "Trash" "${XDG_DATA_HOME:-$HOME/.local/share}/Trash" false
            # The biggest caches of other apps, only to look at
            du -b --max-depth=1 "$cache" 2>/dev/null | sort -rn | sed 1d | grep -vE "/(quickshell|thumbnails)$" | head -4 |
                while IFS=$'\t' read -r bytes path; do
                    jq -cn --arg path "$path" --argjson size "$bytes" '{id: $path, name: ("Cache: " + ($path | split("/") | last)), path: $path, size: $size, clearable: false}'
                done
        } | jq -cs --argjson total "$total" --argjson free "$free" '{total: $total, free: $free, items: map(select(.size > 0)) | sort_by(-.size)}'
        ;;
    clear)
        case "${2:-}" in
            images) target="$cache/quickshell/media" ;;
            thumbnails) target="$cache/thumbnails" ;;
            backups) target="$state/update-backups" ;;
            *) echo "Nothing to clear called '${2:-}'" >&2; exit 2 ;;
        esac
        [[ -d "$target" ]] || exit 0
        find "$target" -mindepth 1 -type f -delete # Folders stay, the running shell writes into them
        ;;
    *) echo "Usage: $0 list | clear <images|thumbnails|backups>" >&2; exit 2 ;;
esac
