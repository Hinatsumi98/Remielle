# 🌙 ii-hina — Hyprland & Quickshell Dotfiles 🌙

*A Zenless Zone Zero rice built around ii-hina's **Moonlight Whispers** outfit. Matugen derives the active Material You palette from the current wallpaper, with ii-hina's moonlight palette as the static fallback.*

[![Last Commit](https://img.shields.io/github/last-commit/Hinatsumi98/ii-hina?style=for-the-badge&color=ee9fbe&logo=git&logoColor=efeaf2&labelColor=0b0a12)](https://github.com/Hinatsumi98/ii-hina/commits/main) [![Stars](https://img.shields.io/github/stars/Hinatsumi98/ii-hina?style=for-the-badge&color=ab9be0&logo=github&logoColor=efeaf2&labelColor=0b0a12)](https://github.com/Hinatsumi98/ii-hina/stargazers) [![License](https://img.shields.io/badge/LICENSE-GPL--3.0-ee9fbe?style=for-the-badge&labelColor=0b0a12)](/LICENSE)

<p align="center">
<img src=".github/assets/ii-hina-banner.jpg" alt="ii-hina Moonlight Whispers Desktop" width="100%" />
</p>

## Previews

<p align="center">
<img src=".github/assets/previews/ii-hina-desktop.jpg" alt="ii-hina Moonlight desktop" width="100%" />
</p>

<p align="center">
<img src=".github/assets/previews/danbooru-sidebar.jpg" alt="Danbooru sidebar" width="49%" />
<img src=".github/assets/previews/settings.jpg" alt="Quickshell settings" width="49%" />
</p>

<p align="center">
<img src=".github/assets/previews/ii-hina-terminal.jpg" alt="ii-hina Fastfetch image preview in Kitty and Konsole" width="100%" />
</p>

## Latest Features

- **Matugen dynamic theming** — Wallpaper changes regenerate a Material You palette with Matugen and update Quickshell, Hyprland/Hyprlock, Kitty, Foot, Fuzzel, Starship, Fastfetch, KDE/Dolphin/Kate/Konsole, Spicetify, GTK 3/4, Kvantum, wlogout, swaylock, Firefox `userChrome`/`userContent` CSS for detected profiles, and the staged NightTab import preset. Manual theme switching, snapshots, and the theme-selector keybind were removed; colors follow the current wallpaper automatically. The desktop quote and NightTab preset keep Hina's line: *“The rules will not protect you, but I will.”*
- **Danbooru sidebar** — Search free-form Danbooru tags with autocomplete and no fixed constraints; extra tags are persisted at `~/.local/state/ii-hina/booru-extra-tags`. The SFW/NSFW rating filter defaults to SFW (`rating:g,s`: General and Safe); NSFW shows all ratings. Anonymous searches are limited by Danbooru to 2 tags; type `/api <username> <api_key>` in the tag input to connect an account (members can search 3 tags, Gold+ unlimited). `/api status`, `/api clear`, and `/api help` manage the connection; credentials are validated before saving and stored with `0600` permissions at `~/.local/state/ii-hina/api-keys.json`. Click an image to open the Danbooru post in your browser, or right-click it (or use the menu button) and choose **Set as background** to download the original into `~/Pictures/ii-hina` and run the wallpaper switcher, which regenerates all Matugen colors. Right-click and choose **Set as terminal image** to replace the Fastfetch portrait with that image.
- **Wallpaper sidebar** — The third left-sidebar tab searches [Wallhaven](https://wallhaven.cc/) with a collapsible panel where every filter is toggleable: categories, purity, sorting/order, toplist range, aspect ratios, minimum resolution, exact resolutions, and color swatches. Right-click (or use the menu button) and choose **Set as background** to download the original into `~/Pictures/ii-hina` and run `switchwall.sh`. The `/api` command belongs to the Danbooru tab, not the Wallpaper tab.
- **Glass Quickshell UI** — The `ii-hina` Quickshell config renders readable frosted-glass panels with a bottom-anchored bar, Matugen-derived tints, soft sheen, and Hyprland backdrop blur. The left sidebar keeps Danbooru first, Translator second, and Wallpaper third (all enabled by default; each can be toggled in Settings). The old manual theme-switcher and `kde-material-you-colors` setups were removed.

## Install

Requires **Hyprland 0.55+** with Lua config support, **Quickshell**, **Matugen**, **Upscayl**, and **Skwd-wall** (installed by `./setup install-deps` on supported distros). Run as a normal user — never with `root` or `sudo`.

```bash
git clone --recurse-submodules https://github.com/Hinatsumi98/ii-hina.git ~/ii-hina
cd ~/ii-hina
chmod +x ./setup ./diagnose ./publish.sh
./setup install
```

The interactive installer and uninstaller use a whiptail terminal UI (falling back to plain terminal prompts if whiptail is unavailable). The installer lets you pick individual steps (or run all):

1. Install dependencies (including Matugen)
2. Set up permissions, defaults, and services
3. Copy config files and extras

Common subcommands:

```bash
./setup install          # interactive installer
./setup install-deps     # dependencies only
./setup install-setups   # permissions/services only
./setup install-files    # config files only
./setup uninstall        # selective uninstaller
./diagnose               # collect environment/version info
```

Installed extras include the `ii-hina` Quickshell config under `~/.config/quickshell/ii-hina/`, the single Matugen template set under `~/.config/matugen/templates/`, `~/.config/matugen/apply-matugen.sh`, generated app configs under `~/.config/matugen/generated/`, the KDE color scheme, Konsole/Kate themes, Fastfetch, the Spicetify theme, Firefox user CSS, and the NightTab import preset staged at `~/.config/illogical-impulse/nighttab/ii-hina-moonlight.json`. Import it from NightTab's **Menu → Data → Restore** screen. The installer seeds the generated palette from the current/default wallpaper. Change the wallpaper from Quickshell (`Ctrl + Super + T`) or a Danbooru/Wallpaper image's **Set as background** action to recolor all apps automatically; to regenerate colors from an image without changing the wallpaper, run:

```bash
~/.config/matugen/apply-matugen.sh /path/to/wallpaper
```

## Keybinds

| Keybind | Action |
| --- | --- |
| `Super + /` | Keybind cheatsheet |
| `Super + Shift + T` | Translate screen content |
| `Ctrl + Super + T` | Wallpaper selector |
| `Ctrl + Super + Alt + T` | Random wallpaper |
| `Super + Alt + W` | Skwd-wall wallpaper selector |
| `Super + Enter` | Terminal |
| `Super + I` | Settings app |

## Base Features

- **Hyprland (Lua)** — Matugen-driven two-tone active borders, frosted-glass blur for Quickshell surfaces, Dolphin, terminals, Kate, and Spotify, centered floating Settings and Welcome windows, and custom overrides in `dots/.config/hypr/custom/`.
- **Quickshell (`ii-hina`)** — Frosted-glass bottom bar, left/right sidebars, dock, notifications, OSD, settings, and wallpaper selector. Reads the live Matugen palette from `~/.config/matugen/generated/palette.json` with static fallbacks; all glass tints, borders, and sheen derive from Matugen variables. ii-hina branding uses the `ii-hina` emblem and custom Settings title.
- **Sidebar** — Danbooru tab first (enabled by default) with free-form tags, tag suggestions, persisted extra tags, and optional `/api` account connection for higher tag limits; Translator tab second (enabled by default) using `trans`; Wallpaper tab third (enabled by default) with Wallhaven search and toggleable filters. Work-safety options to hide sensitive clipboard images and wallpapers remain in Settings.
- **Terminals & shell** — Kitty, Foot, Fish, Starship, and Fastfetch with the default ii-hina portrait (changeable from the Danbooru image context menu) and real image protocols (Kitty `kitty-direct`, Konsole and Foot Sixel) using `--pipe false`.
- **Apps & extras** — Matugen refreshes KDE/Dolphin colors (`kdeglobals` + `ii-hina-moonlight.colors`), Kate highlighting, Konsole, Spicetify `ii-hina`, Kvantum, wlogout, swaylock, Firefox `userChrome`/`userContent`, and the staged NightTab preset.
- **Wallpapers & lock screens** — Bundled 5K (5120×2160) default wallpaper, with Upscayl available for upscaling low-resolution images from the wallpaper switcher. **Skwd-wall** is available on `Super + Alt + W` (`skwd wall toggle`) and uses `~/Pictures/ii-hina`; its external wallpaper command delegates to `switchwall.sh` so Matugen and all ii-hina app colors stay in sync. Hyprlock uses the default wallpaper and receives Matugen colors; swaylock's config is Matugen-generated.

## Credits & License

- Based on [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`illogical-impulse`) and [Hinatsumi98/anastasya](https://github.com/Hinatsumi98/anastasya), with [Quickshell](https://quickshell.outfoxxed.me/).
- *Zenless Zone Zero* and its characters are © HoYoverse. Wallpaper art is fan/official work sourced via [Danbooru](https://danbooru.donmai.us): Moonlight Whispers — [post #11882349](https://danbooru.donmai.us/posts/11882349); night scene — [post #11061701](https://danbooru.donmai.us/posts/11061701) by m3ru; Fastfetch portrait — [post #12786019](https://danbooru.donmai.us/posts/12786019) by haru_(hoyaru_art). The bundled *Northern Twilight / 北国朝暮* default wallpaper is by 乃乃 (pwboss, 2026.12). The desktop/NightTab quote preserves Sorasaki Hina's line. Artwork rights belong to their respective creators.
- Licensed under **GPL-3.0** — see [LICENSE](/LICENSE).
