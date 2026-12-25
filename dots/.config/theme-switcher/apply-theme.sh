#!/usr/bin/env bash
# Apply a bundled theme, overwriting the active configuration files.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEMES_DIR="$SCRIPT_DIR/themes"
THEME_ID="${1:-}"

if [[ -z "$THEME_ID" ]]; then
    echo "Usage: $0 <theme-id>" >&2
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

# Overwrite the active theme files (configs, palettes, assets).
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
fi

# Switch the shell's top-left emblem and refresh the wallpaper if it was the theme default.
if [[ -f "$CONFIG_JSON" ]] && command -v jq >/dev/null 2>&1; then
    tmp_json="$(mktemp "$CONFIG_JSON.XXXXXX")"
    if jq --arg icon "$BAR_ICON" '.bar.topLeftIcon = $icon' "$CONFIG_JSON" > "$tmp_json"; then
        mv -f -- "$tmp_json" "$CONFIG_JSON"
    else
        rm -f -- "$tmp_json"
    fi

    wallpaper_path="$(jq -r '.background.wallpaperPath // ""' "$CONFIG_JSON" 2>/dev/null || true)"
    default_wallpaper="$XDG_CONFIG_HOME/quickshell/$QS_CONFIG/assets/images/default_wallpaper.png"
    switchwall="$XDG_CONFIG_HOME/quickshell/$QS_CONFIG/scripts/colors/switchwall.sh"
    if [[ -f "$switchwall" ]] && [[ -z "$wallpaper_path" || "$wallpaper_path" == "$default_wallpaper" || "$wallpaper_path" == */quickshell/*/assets/images/default_wallpaper.png ]]; then
        bash "$switchwall" "$default_wallpaper" >/dev/null 2>&1 || true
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

# Reload Hyprland so borders and window rules use the new theme.
if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
fi

mkdir -p "$STATE_DIR"
printf '%s\n' "$THEME_ID" > "$STATE_FILE"

restart_qs

if command -v notify-send >/dev/null 2>&1; then
    (
        sleep 0.7
        notify-send -a "Theme selector" "Theme applied: $THEME_NAME" "Theme files overwritten. Restart open apps to refresh every surface." >/dev/null 2>&1 || true
    ) &
fi
