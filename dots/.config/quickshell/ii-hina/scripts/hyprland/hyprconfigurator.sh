#!/usr/bin/env bash
# Changes options in a Hyprland Lua file: with the faster version from scripts/rust if it's built, or else with Python
tools="${XDG_DATA_HOME:-$HOME/.local/share}/ii-hina/bin/ii-hina-tools"
[[ -x "$tools" ]] && "$tools" hyprconfig "$@" 2>/dev/null && exit
exec "$(dirname "${BASH_SOURCE[0]}")/hyprconfigurator.py" "$@"
