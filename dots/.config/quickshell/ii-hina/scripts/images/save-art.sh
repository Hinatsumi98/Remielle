#!/usr/bin/env bash
# Save an image from the sidebar, optionally upscale it and set it as wallpaper.
# Usage: save-art.sh [--apply] [--upscale] [--quiet] -- <url> <destination> [user-agent]
# Prints the path of the saved image.
set -uo pipefail

apply=false upscale=false quiet=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --apply) apply=true ;;
        --upscale) upscale=true ;;
        --quiet) quiet=true ;;
        --) shift; break ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done
url="${1:?missing url}" dest="${2:?missing destination}" user_agent="${3:-}"
switchwall="$(dirname "$(dirname "$(realpath "$0")")")/colors/switchwall.sh"
name="$(basename "$dest")"

say() { $quiet || notify-send -a Shell "$1" "${2:-}" >/dev/null 2>&1 || true; }
fail() { echo "save-art: $1" >&2; notify-send -a Shell -u critical "Image not saved" "$1" >/dev/null 2>&1 || true; exit 1; }

find_upscaler() {
    local dir
    for dir in /usr/share/upscayl /opt/Upscayl/resources /opt/upscayl/resources /usr/lib/upscayl/resources; do
        if [[ -x "$dir/bin/upscayl-bin" && -d "$dir/models" ]]; then echo "$dir"; return 0; fi
    done
    return 1
}

mkdir -p "$(dirname "$dest")" || fail "Couldn't create $(dirname "$dest")"
tmp="$(mktemp -d)" || fail "Couldn't create a temporary folder"
trap 'rm -rf "$tmp"' EXIT

if [[ ! -s "$dest" ]]; then
    curl -fsSL --retry 2 ${user_agent:+-A "$user_agent"} -o "$tmp/download" -- "$url" || fail "Couldn't download $name"
    [[ -s "$tmp/download" ]] || fail "$name was empty"
    mv -f "$tmp/download" "$dest" || fail "Couldn't write to $(dirname "$dest")"
fi

if $upscale; then
    base="$(find_upscaler)" || fail "Upscayl isn't installed"
    width="$(magick identify -format '%w\n' "${dest}[0]" 2>/dev/null | head -1)"
    screen="$(hyprctl monitors -j 2>/dev/null | jq -r '[.[].width] | max // 0' 2>/dev/null)"
    [[ "$screen" =~ ^[0-9]+$ ]] || screen=0
    target=$(( screen > 3840 ? screen : 3840 ))
    [[ "$width" =~ ^[0-9]+$ ]] || fail "Couldn't read $name"
    if (( width >= target )); then
        say "Already high resolution" "$name is ${width}px wide, so it wasn't upscaled"
    else
        upscaled="${dest%.*}_upscaled.jpg"
        if [[ ! -s "$upscaled" ]]; then
            say "Upscaling" "$name (this can take a minute)"
            model=digital-art-4x
            [[ -f "$base/models/$model.bin" ]] || model=upscayl-standard-4x
            exec 9>"${XDG_RUNTIME_DIR:-/tmp}/ii-hina-upscale.lock"
            flock 9 # One at a time, so the GPU isn't overloaded
            "$base/bin/upscayl-bin" -i "$dest" -o "$tmp/big.png" -m "$base/models" -n "$model" -f png >"$tmp/log" 2>&1 \
                && [[ -s "$tmp/big.png" ]] || fail "Upscaling failed: $(grep -iE 'error|fail' "$tmp/log" | head -1)"
            flock -u 9
            magick "$tmp/big.png" -resize "${target}x>" -quality 95 "$tmp/out.jpg" || fail "Couldn't save the upscaled image"
            mv -f "$tmp/out.jpg" "$upscaled" || fail "Couldn't save the upscaled image"
        fi
        dest="$upscaled"
        name="$(basename "$dest")"
    fi
fi

if $apply; then
    bash "$switchwall" --no-upscale-prompt --image "$dest" >/dev/null 2>&1 || fail "Couldn't set the wallpaper"
    say "Background updated" "$name"
else
    say "Download complete" "$dest"
fi
echo "$dest"
