# This is NOT a script for execution, but for loading functions, so NOT need execution permission or shebang.
# shellcheck shell=bash

# Shared plain-terminal menu helpers used by the interactive installer and uninstaller.
# Prompts are printed to stderr and input is read from /dev/tty so command substitution
# can safely capture only the chosen tags. Callers keep non-interactive fallbacks.

II_TUI_BACKTITLE="${II_TUI_BACKTITLE:-ii-hina Setup}"

tui_can_use() {
  [[ -t 0 && -t 1 && -t 2 ]] || return 1
  [[ -n "${TERM:-}" && "${TERM:-dumb}" != "dumb" ]] || return 1
  return 0
}

tui_menu() {
  local title="$1"
  local prompt="$2"
  shift 5
  local tags=() labels=()
  while (( $# >= 2 )); do
    tags+=("$1")
    labels+=("$2")
    shift 2
  done
  local count=${#tags[@]}
  (( count > 0 )) || return 1

  while true; do
    printf '\n%s\n%s\n' "$title" "$prompt" >&2
    local i
    for ((i = 0; i < count; i++)); do
      printf '  %d) %s\n' "$((i + 1))" "${labels[$i]}" >&2
    done
    printf 'Choose 1-%d [Enter=%s, q=cancel]: ' "$count" "${labels[0]}" >&2
    local answer
    if ! IFS= read -r answer < /dev/tty; then
      return 1
    fi
    answer="${answer//$'\r'/}"
    if [[ -z "$answer" ]]; then
      printf '%s\n' "${tags[0]}"
      return 0
    fi
    if [[ "$answer" =~ ^[qQ]$ ]]; then
      return 1
    fi
    if [[ "$answer" =~ ^[0-9]+$ ]] && (( answer >= 1 && answer <= count )); then
      printf '%s\n' "${tags[$((answer - 1))]}"
      return 0
    fi
    printf 'Invalid choice: %s\n' "$answer" >&2
  done
}

tui_checklist() {
  local title="$1"
  local prompt="$2"
  shift 5
  local tags=() labels=() initial=()
  while (( $# >= 3 )); do
    tags+=("$1")
    labels+=("$2")
    initial+=("$3")
    shift 3
  done
  local count=${#tags[@]}
  (( count > 0 )) || return 1

  local -a selected=()
  local i
  for ((i = 0; i < count; i++)); do
    case "${initial[$i]}" in
      ON|on|TRUE|true|1) selected[$i]=1 ;;
      *) selected[$i]=0 ;;
    esac
  done

  while true; do
    printf '\n%s\n%s\n' "$title" "$prompt" >&2
    for ((i = 0; i < count; i++)); do
      local mark='[ ]'
      (( selected[$i] )) && mark='[x]'
      printf '  %2d) %s %s\n' "$((i + 1))" "$mark" "${labels[$i]}" >&2
    done
    printf 'Toggle numbers (e.g. "1 3"), a=all, n=none, d/Enter=confirm, q=cancel: ' >&2
    local answer
    if ! IFS= read -r answer < /dev/tty; then
      return 1
    fi
    answer="${answer//$'\r'/}"
    case "$answer" in
      q|Q)
        return 1
        ;;
      a|A)
        for ((i = 0; i < count; i++)); do selected[$i]=1; done
        ;;
      n|N)
        for ((i = 0; i < count; i++)); do selected[$i]=0; done
        ;;
      ""|d|D)
        for ((i = 0; i < count; i++)); do
          (( selected[$i] )) && printf '%s\n' "${tags[$i]}"
        done
        return 0
        ;;
      *)
        local token
        for token in $answer; do
          if [[ "$token" =~ ^[0-9]+$ ]] && (( token >= 1 && token <= count )); then
            local idx=$((token - 1))
            selected[$idx]=$((1 - selected[$idx]))
          fi
        done
        ;;
    esac
  done
}

tui_yesno() {
  local title="$1"
  local prompt="$2"
  while true; do
    printf '\n%s\n%s\n' "$title" "$prompt" >&2
    printf 'Proceed? [y/N]: ' >&2
    local answer
    if ! IFS= read -r answer < /dev/tty; then
      return 1
    fi
    answer="${answer//$'\r'/}"
    case "$answer" in
      y|Y|yes|YES) return 0 ;;
      n|N|no|NO|"") return 1 ;;
      *) printf 'Please answer y or n.\n' >&2 ;;
    esac
  done
}

tui_msgbox() {
  local title="$1"
  local prompt="$2"
  printf '\n%s\n%s\n' "$title" "$prompt" >&2
  local answer
  IFS= read -r -p "Press Enter to continue..." answer < /dev/tty || true
}

tui_textbox() {
  local title="$1"
  local file="$2"
  printf '\n=== %s ===\n' "$title" >&2
  cat -- "$file" >&2
  local answer
  IFS= read -r -p "Press Enter to continue..." answer < /dev/tty || true
}
