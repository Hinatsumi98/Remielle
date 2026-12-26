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
IMAGE="${1:-}"

if [[ -z "$IMAGE" || ! -f "$IMAGE" ]]; then
    echo "Usage: $0 <wallpaper-image>" >&2
    exit 2
fi
if [[ ! -f "$MATUGEN_CONFIG" || ! -d "$MATUGEN_DIR/templates" ]]; then
    echo "Matugen config/templates are missing under $MATUGEN_DIR." >&2
    exit 2
fi
if ! command -v matugen >/dev/null 2>&1; then
    echo "Matugen is not installed; install it with the Remielle setup installer." >&2
    exit 127
fi

mkdir -p \
    "$GENERATED_DIR" \
    "$XDG_DATA_HOME/color-schemes" \
    "$XDG_DATA_HOME/konsole" \
    "$XDG_DATA_HOME/org.kde.syntax-highlighting/themes"

matugen image "$IMAGE" \
    --config "$MATUGEN_CONFIG" \
    --mode dark \
    --type scheme-tonal-spot \
    --source-color-index 0 \
    --prefer saturation \
    --fallback-color "#ee9fbe" \
    --quiet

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
SPICETIFY_THEME="Remielle"
KDE_SCHEME="RemielleMoonlight"
copy_generated spicetify-color.ini "$XDG_CONFIG_HOME/spicetify/Themes/$SPICETIFY_THEME/color.ini"
copy_generated spicetify-user.css "$XDG_CONFIG_HOME/spicetify/Themes/$SPICETIFY_THEME/user.css"
copy_generated kde-colorscheme.colors "$XDG_DATA_HOME/color-schemes/$KDE_SCHEME.colors"
copy_generated konsole-colorscheme.colorscheme "$XDG_DATA_HOME/konsole/Remielle.colorscheme"
copy_generated kate-syntax.theme "$XDG_DATA_HOME/org.kde.syntax-highlighting/themes/remielle-moonlight.theme"

# NightTab remains a staged import preset; it carries Hina's static quote.
copy_generated nighttab.json "$XDG_CONFIG_HOME/illogical-impulse/nighttab/remielle-moonlight.json"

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
    (setsid spicetify apply >/dev/null 2>&1 < /dev/null &) || true
fi
if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
fi
