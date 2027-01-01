#!/usr/bin/env bash
# Look for missing programs, broken files and stopped services.
# Usage: doctor.sh [--json]
# Only reads, never changes anything. Your home folder is shown as ~, so the output can go in a bug report.
set -uo pipefail
json=false
[[ "${1:-}" == --json ]] && json=true
config="${XDG_CONFIG_HOME:-$HOME/.config}"
state="$HOME/.local/state/ii-hina"
shell_dir="$(realpath "$(dirname "$(realpath "$0")")/../..")"
results=()

# level: ok, info (optional), warn, fail
add() { results+=("$1"$'\x1f'"${2//"$HOME"/\~}"$'\x1f'"${3//"$HOME"/\~}"$'\x1f'"${4//"$HOME"/\~}"); }
install_hint() { command -v pacman >/dev/null && echo "sudo pacman -S $1" || echo "Install the package with $1"; }

program() { # level, command, package, what it's for
    if command -v "$2" >/dev/null 2>&1; then add ok "$2" "" ""; else add "$1" "$2 is missing" "$4" "$(install_hint "$3")"; fi
}
while read -r level name package purpose; do
    [[ -n "$level" ]] && program "$level" "$name" "$package" "$purpose"
done <<'LIST'
fail qs quickshell The shell itself
fail hyprctl hyprland The window manager
fail matugen matugen Colors from the wallpaper
fail jq jq Settings in every script
fail magick imagemagick Wallpaper size and terminal image
fail curl curl Downloads
fail python3 python Lyrics, backups and widget placement
fail wl-copy wl-clipboard Copying
fail notify-send libnotify Notifications from scripts
fail git git Updates
fail rsync rsync Installing and updating
warn cliphist cliphist Clipboard history
warn kitty kitty The updater and terminal actions
warn kdialog kdialog File pickers
warn slurp slurp Choosing a screen area
warn grim grim Screenshots and saving drawings
warn xdg-user-dir xdg-user-dirs Finding your Pictures folder
warn hyprpicker hyprpicker Color picker
warn nmcli networkmanager Wi-Fi panel
warn playerctl playerctl Media keys
warn cava cava Music visualizer
warn hyprsunset hyprsunset Night light
warn ydotool ydotool Pasting from the clipboard list and the on-screen keyboard
warn wf-recorder wf-recorder Screen recording
warn tesseract tesseract Text recognition
warn trans translate-shell Translator
warn qalc libqalculate Calculator in the launcher
info songrec songrec Identify Music
info upscayl upscayl-bin Upscale and set as background
info kdeconnect-cli kdeconnect Phone panel
info scrcpy scrcpy Phone screen from the phone widgets
info adb android-tools Phone screen from the phone widgets
info mpvpaper mpvpaper Video wallpapers
info ffmpeg ffmpeg Video wallpaper thumbnails
info brightnessctl brightnessctl Laptop screen brightness
info ddcutil ddcutil External monitor brightness
LIST

if command -v fc-list >/dev/null; then
    fonts="$(fc-list : family)"
    while IFS='|' read -r level font effect; do
        if grep -qiF "$font" <<<"$fonts"; then add ok "$font" "" ""; else add "$level" "The font $font is missing" "$effect" "Run ./setup install-deps in your ii-hina folder"; fi
    done <<'LIST'
fail|Material Symbols Rounded|Icons show up as words
warn|Google Sans Flex|Text uses another font
warn|Space Grotesk|The clock uses another font
LIST
    grep -qiE "JetBrainsMono N(F|erd)|JetBrains Mono N(F|erd)" <<<"$fonts" && add ok "JetBrains Mono Nerd Font" "" "" \
        || add warn "JetBrains Mono Nerd Font is missing" "Some symbols are boxes" "$(install_hint ttf-jetbrains-mono-nerd)"
fi

json_file() { # level, path, name, fix; missing files are fine when level starts with "optional-"
    local level="${1#optional-}"
    if [[ ! -e "$2" ]]; then
        [[ "$1" == optional-* ]] || add "$level" "$3 is missing" "$2" "$4"
    elif jq -e . "$2" >/dev/null 2>&1; then add ok "$3" "" ""
    else add "$level" "$3 is damaged" "$2 isn't valid JSON" "$4"; fi
}
if command -v jq >/dev/null; then
    json_file fail "$config/illogical-impulse/config.json" "Settings file" "Restore a backup in Settings > Maintenance, or delete the file to start fresh"
    json_file fail "$config/matugen/generated/palette.json" "Color palette" "Change the wallpaper once to create it again"
    json_file optional-warn "$state/library.json" "Favorites and credits" "Restore a backup in Settings > Maintenance"
    json_file optional-warn "$state/clipboard-pins/pins.json" "Pinned clipboard list" "Delete the file to start fresh"
    wallpaper="$(jq -r '.background.wallpaperPath // empty' "$config/illogical-impulse/config.json" 2>/dev/null)"
    wallpaper="${wallpaper#file://}"
    if [[ -z "$wallpaper" || -f "$wallpaper" ]]; then add ok "Wallpaper" "" ""
    else add warn "The wallpaper file is gone" "$wallpaper" "Pick another with Ctrl+Super+T"; fi
fi
[[ -x "$config/matugen/apply-matugen.sh" && -d "$config/matugen/templates" ]] && add ok "Color templates" "" "" \
    || add fail "Color templates are missing" "$config/matugen" "Run ./setup install-files in your ii-hina folder"

# A wrong option in one Hyprland file can stop the files after it from loading
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && hypr_errors="$(timeout 5 hyprctl configerrors 2>/dev/null)"; then
    hypr_errors="$(grep -v '^[[:space:]]*$' <<<"$hypr_errors" | grep -vi '^no errors' | head -1 | cut -c 1-200)"
    if [[ -z "$hypr_errors" ]]; then add ok "Hyprland settings" "" ""
    else add fail "Hyprland's settings have a mistake" "$hypr_errors" "If it names shellOverrides, use Settings > Windows > Use the defaults. Otherwise fix the file it names"; fi
fi
if command -v jq >/dev/null && [[ "$(jq -r '.background.depth.enable // false' "$config/illogical-impulse/config.json" 2>/dev/null)" == true ]]; then
    model="$(jq -r '.background.depth.model // "anime"' "$config/illogical-impulse/config.json")"
    file="$(jq -r --arg id "$model" '.models[] | select(.id == $id) | .file' "$shell_dir/scripts/depth/models.json" 2>/dev/null)"
    if [[ -n "$file" && -f "$state/depth/models/$file" && -d "$state/depth/runtime/onnxruntime" ]]; then add ok "Depth effect" "" ""
    else add warn "The depth effect is on, but its download is missing" "" "Download it again in Settings > Background"; fi
fi

if bash "$shell_dir/scripts/rust/build.sh" --check 2>/dev/null; then add ok "Faster helper" "" ""
elif command -v cargo >/dev/null; then add info "The faster helper isn't built" "Slower scripts do its work" "bash $shell_dir/scripts/rust/build.sh"
else add info "The faster helper isn't built" "Slower scripts do its work. It needs Rust" "$(install_hint rust), then bash $shell_dir/scripts/rust/build.sh"; fi

service() { # level, scope, unit, purpose
    systemctl "$2" cat "$3" >/dev/null 2>&1 || return
    if systemctl "$2" is-active --quiet "$3"; then add ok "$3" "" ""
    elif [[ "$2" == --user ]]; then add "$1" "$3 isn't running" "$4" "systemctl --user enable --now $3"
    else add "$1" "$3 isn't running" "$4" "sudo systemctl enable --now $3"; fi
}
if command -v systemctl >/dev/null; then
    service warn --user pipewire.service Sound
    service warn --user wireplumber.service Sound
    service warn --user ydotool.service "Pasting from the clipboard list"
    service info --user skwd-daemon.service "Skwd-wall wallpaper selector"
    service warn --system NetworkManager.service "Wi-Fi panel"
    service info --system bluetooth.service Bluetooth
fi

repo="$(cat "$state/repo-path" 2>/dev/null)"
[[ -n "$repo" ]] || repo="$HOME/ii-hina"
if [[ -d "$repo/.git" && -f "$repo/setup" ]]; then
    add ok "ii-hina folder" "" ""
    changed="$(diff -rq -x __pycache__ -x .git "$repo/dots/.config/quickshell/ii-hina" "$shell_dir" 2>/dev/null | wc -l)"
    (( changed == 0 )) && add ok "Installed files match the ii-hina folder" "" "" \
        || add info "$changed installed files differ from the ii-hina folder" "Normal if you edited them or haven't updated yet" ""
else
    add warn "The ii-hina folder wasn't found" "The Updates tile can't work" "Run ./setup install-files from the folder you cloned"
fi

free="$(df -B1 --output=avail "$HOME" | tail -1)"
(( free > 2147483648 )) && add ok "Free space" "" "" \
    || add warn "Less than 2 GB of space left" "" "See what's using it in Settings > Maintenance"

if command -v qs >/dev/null && log="$(timeout 5 qs log -c ii-hina --no-color 2>/dev/null)" && [[ -n "$log" ]]; then
    # Only since the last reload
    errors="$(awk '/Reloading configuration/ {text = ""} {text = text "\n" $0} END {print text}' <<<"$log" | grep -E "^ *ERROR|TypeError|ReferenceError" | sort | uniq -c | sort -rn | head -3)"
    if [[ -z "$errors" ]]; then add ok "No errors in the shell's log" "" ""
    else add warn "The shell logged errors" "$(head -1 <<<"$errors" | sed 's/^ *[0-9]* *//' | cut -c 1-200)" "Restart the shell. If it comes back, report it on GitHub"; fi
fi

if $json; then
    printf '%s\n' "${results[@]}" | jq -Rcn '[inputs | split("\u001f") | {level: .[0], name: .[1], detail: .[2], fix: .[3]}]'
    exit 0
fi
declare -A count=([ok]=0 [info]=0 [warn]=0 [fail]=0)
declare -A mark=([info]="·" [warn]="!" [fail]="x")
for level in fail warn info ok; do
    for result in "${results[@]}"; do
        IFS=$'\x1f' read -r kind name detail fix <<<"$result"
        [[ "$kind" == "$level" ]] || continue
        count[$kind]=$((count[$kind] + 1))
        [[ "$kind" == ok ]] && continue
        printf ' %s %s%s\n' "${mark[$kind]}" "$name" "${detail:+ ($detail)}"
        [[ -n "$fix" ]] && printf '     Fix: %s\n' "$fix"
    done
done
printf '\n%d problems, %d warnings, %d optional, %d fine\n' "${count[fail]}" "${count[warn]}" "${count[info]}" "${count[ok]}"
(( count[fail] == 0 ))
