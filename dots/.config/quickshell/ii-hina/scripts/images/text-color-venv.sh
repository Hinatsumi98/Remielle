#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# The faster version from scripts/rust, if it's built and can read this
tools="${XDG_DATA_HOME:-$HOME/.local/share}/ii-hina/bin/ii-hina-tools"
if [[ -x "$tools" ]]; then
    picture="$(mktemp)" # Kept, because the picture can only be read from the pipe once
    trap 'rm -f "$picture"' EXIT
    cat > "$picture"
    "$tools" text-color < "$picture" 2>/dev/null && exit
    exec < "$picture"
fi

source $(eval echo $ILLOGICAL_IMPULSE_VIRTUAL_ENV)/bin/activate
"$SCRIPT_DIR/text_color.py" "$@"
deactivate
