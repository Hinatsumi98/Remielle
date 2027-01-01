#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# The faster version from scripts/rust, if it's built and can read this
tools="${XDG_DATA_HOME:-$HOME/.local/share}/ii-hina/bin/ii-hina-tools"
[[ -x "$tools" ]] && "$tools" quiet-spot "$@" 2>/dev/null && exit

source $(eval echo $ILLOGICAL_IMPULSE_VIRTUAL_ENV)/bin/activate
"$SCRIPT_DIR/least_busy_region.py" "$@"
deactivate
