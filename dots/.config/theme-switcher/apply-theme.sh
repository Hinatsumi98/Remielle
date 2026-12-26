#!/usr/bin/env bash
# Apply a bundled theme and wallpaper background, overwriting the active configuration files.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEMES_DIR="$SCRIPT_DIR/themes"
THEME_ID="${1:-}"
WALLPAPER_ID="${2:-}"

if [[ -z "$THEME_ID" ]]; then
    echo "Usage: $0 <theme-id> [wallpaper-id]" >&2
    exit 2
fi

THEME_ROOT="$THEMES_DIR/$THEME_ID"
THEME_CONF="$THEME_ROOT/theme.conf"
THEME_FILES="$THEME_ROOT/files"
if [[ ! -f "$THEME_CONF" || ! -d "$THEME_FILES" ]]; then
    echo "Unknown theme: $THEME_ID" >&2
    exit 2
fi

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
CONFIG_JSON="$XDG_CONFIG_HOME/illogical-impulse/config.json"
QS_CONFIG="${qsConfig:-ii}"
STATE_DIR="$XDG_STATE_HOME/theme-switcher"
STATE_FILE="$STATE_DIR/current"
WALLPAPER_STATE_FILE="$STATE_DIR/wallpaper"
WALLPAPERS_LIST="$THEME_ROOT/wallpapers.list"
FALLBACK_WALLPAPER_REL=".config/quickshell/ii/assets/images/default_wallpaper.png"

read_field() {
    local file="$1" key="$2" default="${3:-}"
    local line k v
    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ -z "$line" || "$line" == \#* ]] && continue
        k="${line%%=*}"
        v="${line#*=}"
        if [[ "$k" == "$key" ]]; then
            printf '%s' "$v"
            return 0
        fi
    done < "$file"
    printf '%s' "$default"
}

THEME_NAME="$(read_field "$THEME_CONF" name "$THEME_ID")"
BAR_ICON="$(read_field "$THEME_CONF" bar_icon "$THEME_ID")"
KDE_SCHEME="$(read_field "$THEME_CONF" kde_colorscheme "")"
SPICETIFY_THEME="$(read_field "$THEME_CONF" spicetify_theme "$THEME_ID")"
DESKTOP_QUOTE="$(read_field "$THEME_CONF" desktop_quote "")"

DEFAULT_WALLPAPER_ID=""
DEFAULT_WALLPAPER_LABEL=""
DEFAULT_WALLPAPER_REL="$FALLBACK_WALLPAPER_REL"
if [[ -f "$WALLPAPERS_LIST" ]]; then
    while IFS='|' read -r wid wlabel wrel || [[ -n "${wid:-}" ]]; do
        [[ -n "${wid:-}" ]] || continue
        [[ "$wid" == \#* ]] && continue
        if [[ "$wid" == "default" ]]; then
            DEFAULT_WALLPAPER_ID="$wid"
            DEFAULT_WALLPAPER_LABEL="$wlabel"
            DEFAULT_WALLPAPER_REL="${wrel#./}"
            break
        fi
    done < "$WALLPAPERS_LIST"
fi

WALLPAPER_LABEL=""
WALLPAPER_REL=""
if [[ -n "$WALLPAPER_ID" ]]; then
    if [[ -f "$WALLPAPERS_LIST" ]]; then
        found=0
        while IFS='|' read -r wid wlabel wrel || [[ -n "${wid:-}" ]]; do
            [[ -n "${wid:-}" ]] || continue
            [[ "$wid" == \#* ]] && continue
            if [[ "$wid" == "$WALLPAPER_ID" ]]; then
                WALLPAPER_LABEL="$wlabel"
                WALLPAPER_REL="${wrel#./}"
                found=1
                break
            fi
        done < "$WALLPAPERS_LIST"
        if [[ "$found" -ne 1 ]]; then
            echo "Unknown wallpaper: $WALLPAPER_ID for theme $THEME_ID" >&2
            exit 2
        fi
    elif [[ "$WALLPAPER_ID" == "default" ]]; then
        WALLPAPER_LABEL="Default wallpaper"
        WALLPAPER_REL="$FALLBACK_WALLPAPER_REL"
    else
        echo "Unknown wallpaper: $WALLPAPER_ID for theme $THEME_ID" >&2
        exit 2
    fi
    if [[ ! -f "$THEME_FILES/$WALLPAPER_REL" ]]; then
        echo "Missing wallpaper asset: $THEME_FILES/$WALLPAPER_REL" >&2
        exit 2
    fi
fi

is_managed_wallpaper() {
    local path="$1" list rel wid wlabel wrel
    for list in "$THEMES_DIR"/*/wallpapers.list; do
        [[ -f "$list" ]] || continue
        while IFS='|' read -r wid wlabel wrel || [[ -n "${wid:-}" ]]; do
            [[ -n "${wid:-}" ]] || continue
            [[ "$wid" == \#* ]] && continue
            rel="${wrel#./}"
            if [[ "$path" == "$HOME/$rel" ]]; then
                return 0
            fi
        done < "$list"
    done
    return 1
}

# Stop Quickshell before swapping its QML files so it cannot reload a half-written theme.
QS_PATTERN="(^|/)qs -c ${QS_CONFIG}([[:space:]]|$)"
QS_WAS_RUNNING=0
if pgrep -f "$QS_PATTERN" >/dev/null 2>&1; then
    QS_WAS_RUNNING=1
    pkill -f "$QS_PATTERN" >/dev/null 2>&1 || true
    for _ in {1..40}; do
        pgrep -f "$QS_PATTERN" >/dev/null 2>&1 || break
        sleep 0.05
    done
fi

QS_RESTARTED=0
restart_qs() {
    if [[ "$QS_WAS_RUNNING" -eq 1 && "$QS_RESTARTED" -eq 0 ]]; then
        QS_RESTARTED=1
        (setsid qs -c "$QS_CONFIG" >/dev/null 2>&1 < /dev/null &) || true
    fi
}
trap restart_qs EXIT

# Overwrite the active theme files (configs, palettes, wallpapers, assets).
while IFS= read -r -d '' rel; do
    rel="${rel#./}"
    dest="$HOME/$rel"
    mkdir -p "$(dirname -- "$dest")"
    cp -f --preserve=mode -- "$THEME_FILES/$rel" "$dest"
done < <(cd "$THEME_FILES" && find . -type f -print0)

# Firefox userChrome/userContent CSS: update every existing Firefox profile.
if [[ -d "$THEME_ROOT/extras/firefox/chrome" ]]; then
    while IFS= read -r prefs; do
        [[ -n "$prefs" ]] || continue
        profile="$(dirname -- "$prefs")"
        mkdir -p "$profile/chrome"
        cp -f -- "$THEME_ROOT/extras/firefox/chrome/userChrome.css" "$profile/chrome/userChrome.css" 2>/dev/null || true
        cp -f -- "$THEME_ROOT/extras/firefox/chrome/userContent.css" "$profile/chrome/userContent.css" 2>/dev/null || true
    done < <(find "$XDG_CONFIG_HOME/mozilla/firefox" "$HOME/.mozilla/firefox" -maxdepth 2 -name prefs.js 2>/dev/null | sort -u)
fi

# Stage the matching NightTab preset for manual import from the extension.
if [[ -f "$THEME_ROOT/extras/firefox/nighttab.json" ]]; then
    nighttab_dir="$XDG_CONFIG_HOME/illogical-impulse/nighttab"
    mkdir -p "$nighttab_dir"
    cp -f -- "$THEME_ROOT/extras/firefox/nighttab.json" "$nighttab_dir/$THEME_ID.json"

    # Replace the NightTab greeting and name with theme-character text.
    NIGHTTAB_QUOTE="$(read_field "$THEME_CONF" nighttab_quote "")"
    if [[ -n "$NIGHTTAB_QUOTE" ]]; then
        tmp_nighttab="$(mktemp "$nighttab_dir/nighttab.XXXXXX")"
        if jq --arg name "$THEME_NAME" --arg custom "$NIGHTTAB_QUOTE" '.state.header.greeting.name = $name | .state.header.greeting.custom = $custom' "$nighttab_dir/$THEME_ID.json" > "$tmp_nighttab"; then
            mv -f -- "$tmp_nighttab" "$nighttab_dir/$THEME_ID.json"
        else
            rm -f -- "$tmp_nighttab"
        fi
    fi
fi

# Apply the character quote to the Quickshell desktop clock widget.
# Write this after theme files are copied and again near restart so Quickshell
# cannot retain a stale quote from the previous theme snapshot.
apply_desktop_quote() {
    [[ -n "$DESKTOP_QUOTE" && -f "$CONFIG_JSON" ]] || return 0
    local tmp_quote
    tmp_quote="$(mktemp "$CONFIG_JSON.XXXXXX")"
    if jq --arg quote "$DESKTOP_QUOTE" '.background.widgets.clock.quote.enable = true | .background.widgets.clock.quote.text = $quote' "$CONFIG_JSON" > "$tmp_quote"; then
        mv -f -- "$tmp_quote" "$CONFIG_JSON"
    else
        rm -f -- "$tmp_quote"
    fi
}
apply_desktop_quote

# Switch the shell's top-left emblem and apply the selected wallpaper background.
ACTIVE_WALLPAPER_ID=""
ACTIVE_WALLPAPER_REL=""
if [[ -f "$CONFIG_JSON" ]] && command -v jq >/dev/null 2>&1; then
    tmp_json="$(mktemp "$CONFIG_JSON.XXXXXX")"
    if jq --arg icon "$BAR_ICON" '.bar.topLeftIcon = $icon' "$CONFIG_JSON" > "$tmp_json"; then
        mv -f -- "$tmp_json" "$CONFIG_JSON"
    else
        rm -f -- "$tmp_json"
    fi

    wallpaper_path="$(jq -r '.background.wallpaperPath // ""' "$CONFIG_JSON" 2>/dev/null || true)"
    target_wallpaper=""
    if [[ -n "$WALLPAPER_ID" && -n "$WALLPAPER_REL" ]]; then
        target_wallpaper="$HOME/$WALLPAPER_REL"
        ACTIVE_WALLPAPER_ID="$WALLPAPER_ID"
        ACTIVE_WALLPAPER_REL="$WALLPAPER_REL"
    elif [[ -z "$wallpaper_path" ]] || is_managed_wallpaper "$wallpaper_path" || [[ "$wallpaper_path" == */quickshell/*/assets/images/default_wallpaper.png ]]; then
        target_wallpaper="$HOME/$DEFAULT_WALLPAPER_REL"
        ACTIVE_WALLPAPER_ID="$DEFAULT_WALLPAPER_ID"
        ACTIVE_WALLPAPER_REL="$DEFAULT_WALLPAPER_REL"
        WALLPAPER_LABEL="$DEFAULT_WALLPAPER_LABEL"
    fi

    if [[ -n "$target_wallpaper" ]]; then
        switchwall="$XDG_CONFIG_HOME/quickshell/$QS_CONFIG/scripts/colors/switchwall.sh"
        if [[ -f "$switchwall" ]]; then
            bash "$switchwall" "$target_wallpaper" >/dev/null 2>&1 || true
        else
            tmp_json="$(mktemp "$CONFIG_JSON.XXXXXX")"
            if jq --arg path "$target_wallpaper" '.background.wallpaperPath = $path | .background.thumbnailPath = ""' "$CONFIG_JSON" > "$tmp_json"; then
                mv -f -- "$tmp_json" "$CONFIG_JSON"
            else
                rm -f -- "$tmp_json"
            fi
        fi
    fi
fi

# Point Spicetify at the matching bundled theme and apply it in the background.
SPICE_CFG="$XDG_CONFIG_HOME/spicetify/config-xpui.ini"
if [[ -f "$SPICE_CFG" ]]; then
    sed -i -E \
        -e "s/^(current_theme[[:space:]]*=).*/\1 ${SPICETIFY_THEME}/" \
        -e "s/^(color_scheme[[:space:]]*=).*/\1 ${SPICETIFY_THEME}/" \
        "$SPICE_CFG"
    if command -v spicetify >/dev/null 2>&1 && [[ -d "$XDG_CONFIG_HOME/spicetify/Themes/$SPICETIFY_THEME" ]]; then
        (setsid spicetify apply >/dev/null 2>&1 < /dev/null &) || true
    fi
fi

# Re-apply KDE colors so running Plasma apps pick up the new scheme.
if [[ -n "$KDE_SCHEME" ]] && command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    timeout 3s plasma-apply-colorscheme "$KDE_SCHEME" >/dev/null 2>&1 || true
fi

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' >/dev/null 2>&1 || true
    gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' >/dev/null 2>&1 || true
fi

# Remove Hypridle from the live session and configuration; Hyprlock remains available.
pkill -x hypridle >/dev/null 2>&1 || true
rm -f -- "$XDG_CONFIG_HOME/hypr/hypridle.conf" "$XDG_CONFIG_HOME/hypridle.conf"

# Reload Hyprland so borders and window rules use the new theme.
if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
fi

mkdir -p "$STATE_DIR"
printf '%s\n' "$THEME_ID" > "$STATE_FILE"
case "$THEME_ID" in
    anastasya) BOORU_QUERY="anastasya_(genshin_impact) ratio:16/9 ~rating:s ~rating:g";;
    hina) BOORU_QUERY="hina_(blue_archive) ratio:16/9 ~rating:s ~rating:g";;
    *) BOORU_QUERY="remielle_dan ratio:16/9 ~rating:s ~rating:g";;
esac
printf '%s\n' "$BOORU_QUERY" > "$STATE_DIR/booru-query"
# Final synchronization after state/wallpaper updates: reapply both character quotes.
apply_desktop_quote
if [[ -f "$THEME_ROOT/extras/firefox/nighttab.json" ]]; then
    NIGHTTAB_QUOTE="$(read_field "$THEME_CONF" nighttab_quote "")"
    nighttab_dir="$XDG_CONFIG_HOME/illogical-impulse/nighttab"
    mkdir -p "$nighttab_dir"
    nighttab_file="$nighttab_dir/$THEME_ID.json"
    if [[ -n "$NIGHTTAB_QUOTE" && -f "$nighttab_file" ]]; then
        tmp_nighttab="$(mktemp "$nighttab_dir/nighttab.XXXXXX")"
        if jq --arg name "$THEME_NAME" --arg custom "$NIGHTTAB_QUOTE" '.state.header.greeting.name = $name | .state.header.greeting.custom = $custom' "$nighttab_file" > "$tmp_nighttab"; then
            mv -f -- "$tmp_nighttab" "$nighttab_file"
        else
            rm -f -- "$tmp_nighttab"
        fi
    fi
fi
if [[ -n "$ACTIVE_WALLPAPER_ID" ]]; then
    printf '%s\n' "$ACTIVE_WALLPAPER_ID" > "$WALLPAPER_STATE_FILE"
else
    rm -f -- "$WALLPAPER_STATE_FILE"
fi

restart_qs

# Refresh the sidebar Booru service after state changes and Quickshell restarts.
(
    sleep 1.0
    qs -c "$QS_CONFIG" ipc call booru refresh >/dev/null 2>&1 || true
) &

# Quickshell can reload its adapter after restart; rewrite the quote once more after restart settles.
if [[ -n "$DESKTOP_QUOTE" ]]; then
    (
        sleep 1.2
        tmp_quote="$(mktemp "$CONFIG_JSON.XXXXXX")"
        if jq --arg quote "$DESKTOP_QUOTE" '.background.widgets.clock.quote.enable = true | .background.widgets.clock.quote.text = $quote' "$CONFIG_JSON" > "$tmp_quote"; then
            mv -f -- "$tmp_quote" "$CONFIG_JSON"
        else
            rm -f -- "$tmp_quote"
        fi
    ) &
fi

if command -v notify-send >/dev/null 2>&1; then
    (
        sleep 0.7
        if [[ -n "$WALLPAPER_LABEL" ]]; then
            notify-send -a "Theme selector" "Theme applied: $THEME_NAME" "Wallpaper: $WALLPAPER_LABEL. Restart open apps to refresh every surface." >/dev/null 2>&1 || true
        else
            notify-send -a "Theme selector" "Theme applied: $THEME_NAME" "Theme files overwritten. Restart open apps to refresh every surface." >/dev/null 2>&1 || true
        fi
    ) &
fi
