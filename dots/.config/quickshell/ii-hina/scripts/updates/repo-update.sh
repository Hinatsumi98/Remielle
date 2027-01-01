#!/usr/bin/env bash
# Updates ii-hina from its git repository. Never touches system packages.
#   repo-update.sh check    Print how many commits the local clone is behind
#   repo-update.sh update   Pull, then copy only the changed dotfiles into place
#   repo-update.sh undo     Go back to the version before the last update
#   repo-update.sh status   Print the version, and the one undo goes back to, as JSON
# Exit codes: 3 = clone not found, anything else non-zero = failed
set -uo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE_DIR="$HOME/.local/state/ii-hina"
PENDING_FILE="$STATE_DIR/update-pending" # Commit to deploy from if an update was interrupted
UNDO_FILE="$STATE_DIR/update-undo" # "<commit before> <commit after>" of the last update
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

    # The shell reloads on the first changed file, which fails if the rest isn't there yet. Reload it once more.
    # It only does that when a file's content changes, so add an empty line and take it away again.
    if ! g diff --quiet "$old" HEAD -- dots/.config/quickshell; then
        local shell copy
        shell="$(destination dots/.config/quickshell/ii-hina/shell.qml)"
        copy="$(mktemp)"
        if [[ -f "$shell" ]] && cp -p "$shell" "$copy"; then
            sleep 3
            echo >> "$shell"
            sleep 3
            put "$copy" "$shell" || failed=1
        fi
        rm -f "$copy"
    fi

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

# The faster helper in scripts/rust, only when its source changed
build_tools() {
    local script
    script="$(destination dots/.config/quickshell/ii-hina/scripts/rust/build.sh)"
    [[ -f "$script" ]] && { echo; bash "$script"; }
    return 0
}

version_at() { g show "$1:CHANGELOG.md" 2>/dev/null | sed -n 's/^## //p' | head -1; }

# Changelog sections that $1 doesn't have yet, or the commit titles if nobody wrote any
whats_new() {
    local notes
    notes="$(awk 'NR == FNR { if (/^## /) known[$0] = 1; next } /^## / { show = !($0 in known) } show' \
        <(g show "$1:CHANGELOG.md" 2>/dev/null; echo) <(g show "$2:CHANGELOG.md" 2>/dev/null))"
    if [[ -n "$notes" ]]; then
        sed -e 's/^## /Version /' -e 's/^- /  • /' -e 's/\*\*//g' <<<"$notes"
    else
        g --no-pager log --no-decorate --format='  • %s' "$1..$2"
    fi
}

undo() {
    local before after head
    read -r before after 2>/dev/null < <(cat "$UNDO_FILE" 2>/dev/null)
    if [[ -z "${after:-}" ]] || ! g cat-file -e "$before^{commit}" 2>/dev/null || ! g cat-file -e "$after^{commit}" 2>/dev/null; then
        echo "There's no update to undo."
        return 1
    fi
    head="$(g rev-parse HEAD)"
    if [[ "$head" != "$after" && "$head" != "$before" ]]; then
        echo "The clone in $REPO has changed since the update, so it can't be undone here."
        return 1
    fi
    printf 'This goes back to the version from %s:\n  %s\n\nYour settings stay. These changes are removed until you update again:\n\n' \
        "$(g log -1 --format=%cd --date=format:'%d %b %Y' "$before")" "$(g log -1 --format=%s "$before")"
    whats_new "$before" "$after"
    if [[ -t 0 ]]; then
        read -rp $'\nGo back? [y/N] '
        [[ "$REPLY" =~ ^[Yy] ]] || { echo "Nothing was changed."; return 0; }
    fi
    # --keep refuses to touch files with uncommitted changes
    if [[ "$head" == "$after" ]] && ! g reset --quiet --keep "$before"; then
        printf '\nYour clone has its own changes, so nothing was undone.\n'
        return 1
    fi
    deploy "$after" || { printf '\nSome files could not be copied. Undo again to retry.\n'; return 1; }
    build_tools
    rm -f "$UNDO_FILE" "$PENDING_FILE"
    printf '\nDone. The Updates tile will offer the newer version again.\n'
}

status() {
    local before after
    read -r before after 2>/dev/null < <(cat "$UNDO_FILE" 2>/dev/null)
    jq -cn --arg version "$(version_at HEAD)" --arg commit "$(g rev-parse --short HEAD)" \
        --arg undo "$([[ -n "${after:-}" ]] && g log -1 --format='%cd, %s' --date=format:'%d %b %Y' "$before" 2>/dev/null)" \
        '{version: $version, commit: $commit, undo: $undo}'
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
    printf '\nWhat'"'"'s new:\n\n'
    whats_new "$old" "$UPSTREAM"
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
    echo "$old $(g rev-parse HEAD)" > "$UNDO_FILE"
    build_tools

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
    status) status ;;
    update|undo)
        "$1"
        result=$?
        if [[ -t 0 ]]; then read -rp $'\nPress Enter to close. '; fi
        exit $result
        ;;
    *)
        echo "Usage: $0 check|update|undo|status" >&2
        exit 2
        ;;
esac
