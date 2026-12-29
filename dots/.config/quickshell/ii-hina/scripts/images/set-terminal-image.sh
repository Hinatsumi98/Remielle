#!/usr/bin/env bash
# Change the Fastfetch terminal image from a URL.
# Usage: set-terminal-image.sh <url> [user-agent]
set -euo pipefail

url=${1:?usage: set-terminal-image.sh <url> [user-agent]}
user_agent=${2:-}

config_home=${XDG_CONFIG_HOME:-$HOME/.config}
dest_dir="${config_home}/fastfetch"
dest="${dest_dir}/ii-hina.png"
tmp=""
tmp_png=""

cleanup() {
  if [[ -n "$tmp" && -f "$tmp" ]]; then rm -f -- "$tmp"; fi
  if [[ -n "$tmp_png" && -f "$tmp_png" ]]; then rm -f -- "$tmp_png"; fi
}
trap cleanup EXIT

fail() {
  local message="$1"
  printf 'set-terminal-image: %s\n' "$message" >&2
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a 'Shell' -u critical 'Terminal image update failed' "$message" >/dev/null 2>&1 || true
  fi
  exit 1
}

mkdir -p -- "$dest_dir" || fail "Could not create ${dest_dir}"
tmp=$(mktemp "${dest_dir}/.terminal-image.XXXXXX") || fail "Could not create a temporary file"

if [[ -n "$user_agent" ]]; then
  curl -fsSL --retry 2 -H "User-Agent: ${user_agent}" --output "$tmp" -- "$url" \
    || fail "Could not download the selected image."
else
  curl -fsSL --retry 2 --output "$tmp" -- "$url" \
    || fail "Could not download the selected image."
fi
[[ -s "$tmp" ]] || fail "Downloaded image was empty."

if command -v magick >/dev/null 2>&1; then
  image_tool=(magick)
elif command -v convert >/dev/null 2>&1; then
  image_tool=(convert)
else
  fail "ImageMagick is required to prepare the terminal image."
fi

tmp_png=$(mktemp "${dest_dir}/.terminal-image.XXXXXX.png") || fail "Could not create a temporary PNG"
"${image_tool[@]}" "$tmp" -auto-orient -resize '1024x1024>' -strip "PNG32:${tmp_png}" \
  || fail "Could not decode the selected image."
chmod 644 -- "$tmp_png"
mv -f -- "$tmp_png" "$dest" || fail "Could not save the terminal image."
tmp_png=""

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a 'Shell' 'Terminal image updated' 'Fastfetch will use the selected image.' >/dev/null 2>&1 || true
fi
