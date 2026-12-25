#!/usr/bin/env bash
# Theme selector — opens the visual Quickshell theme selector.
set -euo pipefail

QS_CONFIG="${qsConfig:-ii}"
if command -v qs >/dev/null 2>&1 && qs -c "$QS_CONFIG" ipc call themeSelector toggle >/dev/null 2>&1; then
    exit 0
fi

notify-send -a "Theme selector" "Theme selector unavailable" "Start Quickshell (qs -c $QS_CONFIG) to use the visual theme selector." >/dev/null 2>&1 || true
exit 1
