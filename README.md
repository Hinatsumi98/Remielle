# 🌙 Remielle — Hyprland & Quickshell Dotfiles 🌙

*A Zenless Zone Zero rice built around Remielle Dan's **Moonlight Whispers** outfit: midnight-veil surfaces, Moonlight Rose accents (`#EE9FBE`), and Dusk Violet highlights (`#AB9BE0`).*

[![Last Commit](https://img.shields.io/github/last-commit/Hinatsumi98/Remielle?style=for-the-badge&color=ee9fbe&logo=git&logoColor=efeaf2&labelColor=0b0a12)](https://github.com/Hinatsumi98/Remielle/commits/main) [![Stars](https://img.shields.io/github/stars/Hinatsumi98/Remielle?style=for-the-badge&color=ab9be0&logo=github&logoColor=efeaf2&labelColor=0b0a12)](https://github.com/Hinatsumi98/Remielle/stargazers) [![License](https://img.shields.io/badge/LICENSE-GPL--3.0-ee9fbe?style=for-the-badge&labelColor=0b0a12)](/LICENSE)

<p align="center">
<img src=".github/assets/remielle-banner.jpg" alt="Remielle Moonlight Whispers Desktop" width="100%" />
</p>

## Previews

<p align="center">
<img src=".github/assets/previews/theme-selector.jpg" alt="Three-theme visual theme selector" width="100%" />
</p>

<p align="center">
<img src=".github/assets/previews/remielle-desktop.jpg" alt="Remielle Moonlight desktop" width="49%" />
<img src=".github/assets/previews/anastasya-desktop.jpg" alt="Anastasya Cryo desktop" width="49%" />
<img src=".github/assets/previews/hina-desktop.jpg" alt="Sorasaki Hina Dark desktop" width="49%" />
</p>

<p align="center">
<img src=".github/assets/previews/danbooru-sidebar.jpg" alt="Danbooru sidebar" width="49%" />
<img src=".github/assets/previews/settings.jpg" alt="Quickshell settings" width="49%" />
</p>

<p align="center">
<img src=".github/assets/previews/remielle-terminal.jpg" alt="Remielle Fastfetch image preview in Kitty and Konsole" width="49%" />
<img src=".github/assets/previews/anastasya-terminal.jpg" alt="Anastasya Fastfetch image preview in Kitty and Konsole" width="49%" />
</p>

## Latest Features

- **Visual theme selector** — Press `Super + Alt + T` for the Quickshell **Theme selector**: each theme appears as a background card with its preview and name.
  - **✦ Remielle Moonlight** — *Moonlight Whispers* 3840×2160 background
  - **❄ Anastasya Cryo** — *Cryo Default* 3840×2160 background
   - **♛ Sorasaki Hina** — *Dark Hina* 3840×2160 background
  - Picking a card overwrites the active theme files (Quickshell palette/branding, Hyprland, hyprlock, terminals, fuzzel, starship, KDE/Konsole/Kate, Kvantum, wlogout, swaylock, fastfetch, Spicetify, Firefox/NightTab), applies its background, updates the bar emblem, reloads Hyprland, and restarts Quickshell.
  - The active theme and wallpaper are tracked in `~/.local/state/theme-switcher/`. Direct usage: `~/.config/theme-switcher/apply-theme.sh <theme>`.
- **Fixed Danbooru sidebar** — A single **Danbooru** tab with a theme-aware query: Remielle uses `remielle_dan ratio:16/9 ~rating:s ~rating:g`, Anastasya uses `anastasya_(genshin_impact) ratio:16/9 ~rating:s ~rating:g`, and Hina uses `hina_(blue_archive) ratio:16/9 ~rating:s ~rating:g`. Cards show original images, clicking opens the Danbooru post, and downloads go to `~/Pictures/Remielle`. No provider picker, custom tags, NSFW toggle, or other boorus.
- **Leaner build** — The AI assistant and dynamic matugen/KDE Material You theming were removed. The **screen translator** (`Super + Shift + T` and the sidebar Translator tab) remains.
- **Static Moonlight theme** — No runtime palette generation; the same pink-led palette is used everywhere, including terminals, KDE, Firefox/NightTab, and the Quickshell shell.

## Install

Requires **Hyprland 0.55+** with Lua config support and **Quickshell**. Run as a normal user — never with `root` or `sudo`.

```bash
git clone --recurse-submodules https://github.com/Hinatsumi98/Remielle.git ~/Remielle
cd ~/Remielle
chmod +x ./setup ./diagnose ./publish.sh
./setup install
```

The interactive installer lets you pick individual steps (or run all):

1. Install dependencies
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

Installed extras include KDE color schemes, Konsole/Kate themes, Fastfetch, Spicetify themes, Firefox user CSS, NightTab presets, and all three theme snapshots. After install, switch themes at any time with `Super + Alt + T`.

## Keybinds

| Keybind | Action |
| --- | --- |
| `Super + /` | Keybind cheatsheet |
| `Super + Alt + T` | Visual theme selector |
| `Super + Shift + T` | Translate screen content |
| `Super + Enter` | Terminal |
| `Super + I` | Settings app |

## Base Features

- **Hyprland (Lua)** — Dual-tone rose-to-violet active borders, centered/blurred windows for Settings, Welcome, Dolphin, and terminals, plus custom keybind hooks in `dots/.config/hypr/custom/`.
- **Quickshell (`ii`)** — Bar, sidebar, dock, notifications, OSD, settings, visual theme selector, and wallpaper selector. Remielle branding uses the `remielle` emblem and custom Settings title.
- **Sidebar** — Fixed Danbooru tab and the kept Translator; work-safety and privacy filters remain.
- **Terminals & shell** — Kitty, Foot, Fish, Starship, and Fastfetch with per-terminal portrait output.
- **Apps & extras** — Dolphin/KDE dark colors, Kate highlighting, Spicetify themes, Kvantum, wlogout, Firefox `userChrome`/`userContent`, and NightTab presets.
- **Wallpapers & lock screens** — Bundled 4K (3840×2160) default wallpapers across all three themes, with matching themed `hyprlock` and `swaylock` configs.

## Credits & License

- Based on [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`illogical-impulse`) and [Hinatsumi98/anastasya](https://github.com/Hinatsumi98/anastasya), with [Quickshell](https://quickshell.outfoxxed.me/).
- *Zenless Zone Zero* and its characters are © HoYoverse. Wallpaper art is fan/official work sourced via [Danbooru](https://danbooru.donmai.us): Moonlight Whispers — [post #11882349](https://danbooru.donmai.us/posts/11882349); night scene — [post #11061701](https://danbooru.donmai.us/posts/11061701) by m3ru. Anastasya backgrounds — [post #12753371](https://danbooru.donmai.us/posts/12753371) by yuika_yui and [post #11974005](https://danbooru.donmai.us/posts/11974005) by xiongmao_wa; Fastfetch portrait — [post #12786019](https://danbooru.donmai.us/posts/12786019) by haru_(hoyaru_art). Hina wallpaper — [post #12752269](https://danbooru.donmai.us/posts/12752269) by magaqq123. Artwork rights belong to their respective creators.
- Licensed under **GPL-3.0** — see [LICENSE](/LICENSE).
