#!/usr/bin/env bash
# Updates ii-hina from its git repository. Never touches system packages.
#   repo-update.sh check    Print how many commits the local clone is behind
#   repo-update.sh update   Pull, then copy only the changed dotfiles into place
# Exit codes: 3 = clone not found, anything else non-zero = failed
set -uo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE_DIR="$HOME/.local/state/ii-hina"
PENDING_FILE="$STATE_DIR/update-pending" # Commit to deploy from if an update was interrupted
export GIT_TERMINAL_PROMPT=0

find_repo() {
    local dir
    for dir in "$(cat "$STATE_DIR/repo-path" 2>/dev/null)" "$HOME/ii-hina"; do
        if [[ -n "$dir" && -f "$dir/setup" && -d "$dir/dots/.config/quickshell/ii-hina" ]] \
            && git -C "$dir" rev-parse --git-dir >/dev/null 2>&1; then
            realpath "$dir"
            return 0
        fi
    done
    return 1
}

REPO="$(find_repo)" || { echo "ii-hina clone not found. Run ./setup install-files from it once." >&2; exit 3; }
g() { git -C "$REPO" "$@"; }

UPSTREAM="$(g rev-parse --abbrev-ref '@{u}' 2>/dev/null)" || UPSTREAM="origin/main"
fetch() { timeout 60 git -C "$REPO" fetch --quiet "${UPSTREAM%%/*}"; }

# The commit the installed files come from
base_commit() {
    local pending
    pending="$(cat "$PENDING_FILE" 2>/dev/null)"
    if [[ -n "$pending" ]] && g merge-base --is-ancestor "$pending" HEAD 2>/dev/null; then
        echo "$pending"
    else
        g rev-parse HEAD
    fi
}

destination() {
    case "$1" in
        dots/.config/*) echo "$CONFIG_HOME/${1#dots/.config/}" ;;
        dots/.local/share/*) echo "$DATA_HOME/${1#dots/.local/share/}" ;;
        *) echo "$HOME/${1#dots/}" ;;
    esac
}

# Rename into place so the running shell never reads a half-written file
put() { mkdir -p "$(dirname "$2")" && cp -p "$1" "$2.tmp.$$" && mv -f "$2.tmp.$$" "$2"; }

deploy() {
    local old="$1" status path src dest failed=0
    local backup="$STATE_DIR/update-backups/$(date +%Y%m%d-%H%M%S)"
    local -a kept=() backed_up=()

    while IFS= read -r -d '' status && IFS= read -r -d '' path; do
        src="$REPO/$path"
        dest="$(destination "$path")"
        # Skip dotfiles that are symlinked to the clone
        [[ "$(realpath -m "$dest")" == "$REPO"/* ]] && continue

        if [[ -d "$src" ]]; then # Submodule
            mkdir -p "$dest" && rsync -a --exclude=.git "$src/" "$dest/" || failed=1
            continue
        fi

        if [[ ! -e "$dest" ]]; then
            # Wallpapers are optional, see choose_wallpapers in the installer
            [[ "$path" == dots/Pictures/* && "$(cat "$STATE_DIR/wallpapers" 2>/dev/null)" == skip ]] && continue
            # Files that were removed or never installed stay that way
            if [[ "$status" == A ]]; then put "$src" "$dest" || failed=1; fi
            continue
        fi
        [[ "$status" != D ]] && cmp -s "$src" "$dest" && continue

        if ! g show "$old:$path" 2>/dev/null | cmp -s - "$dest"; then # Edited locally
            if [[ "$path" == dots/.config/quickshell/* ]]; then
                # The shell has to stay consistent, so back up the edit and replace it
                if ! { mkdir -p "$(dirname "$backup/$path")" && cp -p "$dest" "$backup/$path"; }; then
                    failed=1
                    continue
                fi
                backed_up+=("$dest")
            else
                if [[ "$status" != D ]]; then put "$src" "$dest.new" || failed=1; fi
                kept+=("$dest")
                continue
            fi
        fi
        if [[ "$status" == D ]]; then rm -f "$dest" || failed=1; else put "$src" "$dest" || failed=1; fi
    done < <(g diff --name-status --no-renames -z "$old" HEAD -- dots)

    if (( ${#kept[@]} )); then
        printf '\nKept your edited files (new versions saved next to them as .new):\n'
        printf '  %s\n' "${kept[@]}"
    fi
    if (( ${#backed_up[@]} )); then
        printf '\nReplaced edited shell files (your versions are in %s):\n' "$backup"
        printf '  %s\n' "${backed_up[@]}"
    fi
    return $failed
}

update() {
    local old
    echo "Checking $REPO for updates..."
    fetch || { echo "Couldn't reach the repository."; return 1; }
    old="$(base_commit)"
    if [[ "$(g rev-list --count "$old..$UPSTREAM")" == 0 ]]; then
        echo "Already up to date."
        return 0
    fi
    printf '\nNew changes:\n'
    g --no-pager log --no-decorate --format='  %h %s' "$old..$UPSTREAM"
    echo

    mkdir -p "$STATE_DIR" && echo "$old" > "$PENDING_FILE" || return 1
    if ! g merge --ff-only --quiet "$UPSTREAM"; then
        # Keep it if an earlier interrupted update still has files to deploy
        [[ "$old" == "$(g rev-parse HEAD)" ]] && rm -f "$PENDING_FILE"
        printf '\nYour clone has its own changes, so nothing was updated.\nCommit or stash them in %s, then try again.\n' "$REPO"
        return 1
    fi
    g submodule update --init --recursive --quiet || return 1
    deploy "$old" || { printf '\nSome files could not be copied. Run the update again to retry.\n'; return 1; }
    rm -f "$PENDING_FILE"

    if ! g diff --quiet "$old" HEAD -- sdata; then
        printf '\nInstaller or dependency files changed. If something is missing, run:\n  cd %q && ./setup install-deps\n' "$REPO"
    fi
    printf '\nii-hina is up to date.\n'
}

case "${1:-}" in
    check)
        fetch || exit 1
        g rev-list --count "$(base_commit)..$UPSTREAM"
        ;;
    update)
        update
        result=$?
        if [[ -t 0 ]]; then read -rp $'\nPress Enter to close. '; fi
        exit $result
        ;;
    *)
        echo "Usage: $0 check|update" >&2
        exit 2
        ;;
esac
