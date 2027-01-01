#!/usr/bin/env bash
# Generate a wallpaper-derived Material You palette with Matugen and apply it
# to every installed themed surface (Quickshell, Hyprland, terminals, KDE,
# Dolphin, Kate, Konsole, Spicetify, Firefox/NightTab, Fastfetch, GTK, etc.).
set -euo pipefail

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
MATUGEN_DIR="$XDG_CONFIG_HOME/matugen"
MATUGEN_CONFIG="$MATUGEN_DIR/config.toml"
GENERATED_DIR="$MATUGEN_DIR/generated"
SHELL_CONFIG="$XDG_CONFIG_HOME/illogical-impulse/config.json"
IMAGE="${1:-}"
[[ $# -gt 0 ]] && shift

# Style and dark/light come from the shell's settings unless they're passed along
TYPE="$(jq -r '.appearance.palette.type // empty' "$SHELL_CONFIG" 2>/dev/null || true)"
MODE="$(jq -r '.appearance.palette.mode // empty' "$SHELL_CONFIG" 2>/dev/null || true)"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --type) TYPE="${2:?missing type}"; shift 2 ;;
        --mode) MODE="${2:?missing mode}"; shift 2 ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
done
[[ "$TYPE" =~ ^scheme-[a-z-]+$ ]] || TYPE=scheme-tonal-spot
[[ "$MODE" == light ]] || MODE=dark

if [[ -z "$IMAGE" || ! -f "$IMAGE" ]]; then
    echo "Usage: $0 <wallpaper-image> [--type scheme-...] [--mode dark|light]" >&2
    exit 2
fi
if [[ ! -f "$MATUGEN_CONFIG" || ! -d "$MATUGEN_DIR/templates" ]]; then
    echo "Matugen config/templates are missing under $MATUGEN_DIR." >&2
    exit 2
fi
if ! command -v matugen >/dev/null 2>&1; then
    echo "Matugen is not installed; install it with the ii-hina setup installer." >&2
    exit 127
fi

mkdir -p \
    "$GENERATED_DIR" \
    "$XDG_DATA_HOME/color-schemes" \
    "$XDG_DATA_HOME/konsole" \
    "$XDG_DATA_HOME/org.kde.syntax-highlighting/themes"

# One run at a time, so quick changes can't mix their files
exec 9>"$GENERATED_DIR/.lock"
flock 9

matugen image "$IMAGE" \
    --config "$MATUGEN_CONFIG" \
    --mode "$MODE" \
    --type "$TYPE" \
    --source-color-index 0 \
    --prefer saturation \
    --fallback-color "#ee9fbe" \
    --quiet

if [[ "$MODE" == light ]]; then
    sed -i 's/^Theme=breeze-dark$/Theme=breeze/' "$GENERATED_DIR/kdeglobals"
    sed -i 's/"style": *"dark"/"style":"light"/' "$GENERATED_DIR/nighttab.json"
fi

copy_generated() {
    local name="$1" target="$2"
    local source="$GENERATED_DIR/$name"
    [[ -s "$source" ]] || { echo "Matugen output missing: $name" >&2; return 1; }
    mkdir -p "$(dirname -- "$target")"
    cp -f -- "$source" "$target"
}

# Live common config consumers.
copy_generated kitty.conf "$XDG_CONFIG_HOME/kitty/kitty.conf"
copy_generated foot.ini "$XDG_CONFIG_HOME/foot/foot.ini"
copy_generated fuzzel.ini "$XDG_CONFIG_HOME/fuzzel/fuzzel.ini"
copy_generated hyprland-colors.lua "$XDG_CONFIG_HOME/hypr/hyprland/colors.lua"
copy_generated hyprlock-colors.conf "$XDG_CONFIG_HOME/hypr/hyprlock/colors.conf"
copy_generated starship.toml "$XDG_CONFIG_HOME/starship.toml"
copy_generated kvantum.kvconfig "$XDG_CONFIG_HOME/Kvantum/MaterialAdw/MaterialAdw.kvconfig"
copy_generated kvantum.svg "$XDG_CONFIG_HOME/Kvantum/MaterialAdw/MaterialAdw.svg"
copy_generated wlogout.css "$XDG_CONFIG_HOME/wlogout/style.css"
copy_generated swaylock.conf "$XDG_CONFIG_HOME/swaylock/config"
copy_generated kdeglobals "$XDG_CONFIG_HOME/kdeglobals"
copy_generated fastfetch.jsonc "$XDG_CONFIG_HOME/fastfetch/config.jsonc"
copy_generated gtk-3.css "$XDG_CONFIG_HOME/gtk-3.0/gtk.css"
copy_generated gtk-4.css "$XDG_CONFIG_HOME/gtk-4.0/gtk.css"

# Desktop apps keep their configured names while receiving fresh Matugen colors.
SPICETIFY_THEME="ii-hina"
KDE_SCHEME="ii-hina-moonlight"
copy_generated spicetify-color.ini "$XDG_CONFIG_HOME/spicetify/Themes/$SPICETIFY_THEME/color.ini"
copy_generated spicetify-user.css "$XDG_CONFIG_HOME/spicetify/Themes/$SPICETIFY_THEME/user.css"
copy_generated kde-colorscheme.colors "$XDG_DATA_HOME/color-schemes/$KDE_SCHEME.colors"
copy_generated konsole-colorscheme.colorscheme "$XDG_DATA_HOME/konsole/ii-hina.colorscheme"
copy_generated kate-syntax.theme "$XDG_DATA_HOME/org.kde.syntax-highlighting/themes/ii-hina-moonlight.theme"

# NightTab remains a staged import preset; it carries Hina's static quote.
copy_generated nighttab.json "$XDG_CONFIG_HOME/illogical-impulse/nighttab/ii-hina-moonlight.json"

# Apply the Matugen Firefox CSS to every discovered profile.
for css in userChrome userContent; do
    generated="$GENERATED_DIR/firefox-${css}.css"
    [[ -s "$generated" ]] || continue
    while IFS= read -r prefs; do
        [[ -n "$prefs" ]] || continue
        profile="$(dirname -- "$prefs")"
        mkdir -p "$profile/chrome"
        cp -f -- "$generated" "$profile/chrome/$css.css"
    done < <(find "$XDG_CONFIG_HOME/mozilla/firefox" "$HOME/.mozilla/firefox" -maxdepth 2 -name prefs.js 2>/dev/null | sort -u)
done

# Publish the Quickshell palette atomically last, after all other files are ready.
palette_next="$GENERATED_DIR/palette.next.json"
[[ -s "$palette_next" ]] || { echo "Matugen output missing: palette.next.json" >&2; exit 1; }
mv -f -- "$palette_next" "$GENERATED_DIR/palette.json"

# Reload running apps that can pick up the new colors without restarting.
if command -v plasma-apply-colorscheme >/dev/null 2>&1 && [[ -f "$XDG_DATA_HOME/color-schemes/$KDE_SCHEME.colors" ]]; then
    timeout 3s plasma-apply-colorscheme "$KDE_SCHEME" >/dev/null 2>&1 || true
fi
if command -v spicetify >/dev/null 2>&1 && [[ -d "$XDG_CONFIG_HOME/spicetify/Themes/$SPICETIFY_THEME" ]]; then
    (setsid spicetify apply >/dev/null 2>&1 < /dev/null 9>&- &) || true
fi
if command -v gsettings >/dev/null 2>&1; then
    gtk_theme=adw-gtk3-dark
    [[ "$MODE" == light ]] && gtk_theme=adw-gtk3
    gsettings set org.gnome.desktop.interface color-scheme "prefer-$MODE" 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme" 2>/dev/null || true
fi
if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
fi
