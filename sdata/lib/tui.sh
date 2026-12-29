# This is NOT a script for execution, but for loading functions, so NOT need execution permission or shebang.
# shellcheck shell=bash

# Shared terminal UI helpers used by the interactive installer and uninstaller.
# When whiptail is unavailable (or the session is not attached to a terminal),
# callers fall back to their plain terminal prompts.

II_TUI_BACKTITLE="${II_TUI_BACKTITLE:-ii-hina Setup}"

tui_can_use() {
  [[ -t 0 && -t 1 && -t 2 ]] || return 1
  [[ -n "${TERM:-}" && "${TERM:-dumb}" != "dumb" ]] || return 1
  command -v whiptail >/dev/null 2>&1
}

tui_menu() {
  local title="$1"
  local prompt="$2"
  local height="$3"
  local width="$4"
  local menu_height="$5"
  shift 5
  whiptail --backtitle "$II_TUI_BACKTITLE" --title "$title" \
    --menu "$prompt" "$height" "$width" "$menu_height" "$@" 3>&1 1>&2 2>&3
}

tui_checklist() {
  local title="$1"
  local prompt="$2"
  local height="$3"
  local width="$4"
  local list_height="$5"
  shift 5
  whiptail --backtitle "$II_TUI_BACKTITLE" --title "$title" --separate-output \
    --checklist "$prompt" "$height" "$width" "$list_height" "$@" 3>&1 1>&2 2>&3
}

tui_yesno() {
  local title="$1"
  local prompt="$2"
  local height="${3:-10}"
  local width="${4:-76}"
  whiptail --backtitle "$II_TUI_BACKTITLE" --title "$title" \
    --yesno "$prompt" "$height" "$width" 3>&1 1>&2 2>&3
}

tui_msgbox() {
  local title="$1"
  local prompt="$2"
  local height="${3:-10}"
  local width="${4:-76}"
  whiptail --backtitle "$II_TUI_BACKTITLE" --title "$title" \
    --msgbox "$prompt" "$height" "$width" 3>&1 1>&2 2>&3
}

tui_textbox() {
  local title="$1"
  local file="$2"
  local height="${3:-22}"
  local width="${4:-88}"
  whiptail --backtitle "$II_TUI_BACKTITLE" --title "$title" \
    --textbox "$file" "$height" "$width" 3>&1 1>&2 2>&3
}
