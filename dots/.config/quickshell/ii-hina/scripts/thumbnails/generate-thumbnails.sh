#!/usr/bin/env bash
# Makes the thumbnails of a folder: generate-thumbnails.sh <normal|large|x-large|xx-large> <folder>
# Uses the faster version from scripts/rust if it's built, then GNOME's library, then ImageMagick.
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tools="${XDG_DATA_HOME:-$HOME/.local/share}/ii-hina/bin/ii-hina-tools"
[[ -x "$tools" ]] && "$tools" thumbs --size "$1" --directory "$2" 2>/dev/null && exit
"$here/thumbgen-venv.sh" --size "$1" --machine_progress -d "$2" || "$here/generate-thumbnails-magick.sh" --size "$1" -d "$2"
