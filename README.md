# 🌙 ii-hina — Hyprland & Quickshell Dotfiles 🌙

*A Hyprland & Quickshell rice with Matugen dynamic theming. Wallpaper changes regenerate a Material You palette, with ii-hina's static palette as the fallback.*

[![Last Commit](https://img.shields.io/github/last-commit/Hinatsumi98/ii-hina?style=for-the-badge&color=ee9fbe&logo=git&logoColor=efeaf2&labelColor=0b0a12)](https://github.com/Hinatsumi98/ii-hina/commits/main) [![Stars](https://img.shields.io/github/stars/Hinatsumi98/ii-hina?style=for-the-badge&color=ab9be0&logo=github&logoColor=efeaf2&labelColor=0b0a12)](https://github.com/Hinatsumi98/ii-hina/stargazers) [![License](https://img.shields.io/badge/LICENSE-GPL--3.0-ee9fbe?style=for-the-badge&labelColor=0b0a12)](/LICENSE)

## Gallery

| Dark | Light |
|---|---|
| ![Dark desktop with the companion, petals and right sidebar](.github/assets/previews/desktop-dark.jpg) | ![The same desktop in light mode](.github/assets/previews/desktop-light.jpg) |

| Settings: color styles, scenes, companion and petals | Lock screen with the next event and companion |
|---|---|
| ![Three settings pages](.github/assets/previews/settings-pages.jpg) | ![Lock screen](.github/assets/previews/lock-screen.jpg) |

Wallpaper by hasune. See [CREDITS.md](CREDITS.md).

## Features

- **Matugen dynamic theming** — Wallpaper changes regenerate a Material You palette with Matugen and update Quickshell, Hyprland/Hyprlock, Kitty, Foot, Fuzzel, Starship, Fastfetch, KDE/Dolphin/Kate/Konsole, Spicetify, GTK 3/4, Kvantum, wlogout, swaylock, Firefox `userChrome`/`userContent` CSS for detected profiles, and the staged NightTab import preset. Colors follow the current wallpaper automatically.
- **Danbooru sidebar** — Search free-form Danbooru tags with autocomplete and no fixed constraints; extra tags persist at `~/.local/state/ii-hina/booru-extra-tags`. The SFW/NSFW rating filter defaults to SFW (`rating:g,s`: General and Safe); the **Toggles** settings page can enable a strict rating gate to use `rating:g` (General only) for SFW searches instead, while NSFW shows all ratings. Anonymous searches are limited by Danbooru to 2 tags; type `/api <username> <api_key>` in the tag input to connect an account (members can search 3 tags, Gold+ unlimited). `/api status`, `/api clear`, and `/api help` manage the connection; credentials are validated before saving and stored with `0600` permissions at `~/.local/state/ii-hina/api-keys.json`. Click an image to open the post, or right-click it (or use the menu button) and choose **Set as background** to download the original into `~/Pictures/ii-hina` and run the wallpaper switcher, which regenerates all Matugen colors. Right-click and choose **Set as terminal image** to replace the Fastfetch portrait with that image.
- **Wallpaper sidebar** — The third left-sidebar tab has two switchable modes: [Wallhaven](https://wallhaven.cc/) (default) and [Konachan](https://konachan.com/). Wallhaven has a collapsible panel where every filter is toggleable: categories, purity, sorting/order, toplist range, aspect ratios, minimum resolution, exact resolutions, and color swatches. Konachan mode supports tag search plus rating, sorting, minimum score, minimum resolution, and aspect-ratio filters. Right-click (or use the menu button) and choose **Set as background** to download the original into `~/Pictures/ii-hina` and run `switchwall.sh`.
- **Art library** — The heart on an image keeps it in the **Favorites** view of the Danbooru and Wallpaper tabs. The bookmark button saves the current search as a one-click chip, and **Hidden tags** filters Danbooru results after they load, so it doesn't use up the search tag limit. The image menu shows the artist and the colors the desktop would get, and can **Upscale and set as background** through Upscayl. Downloads remember their artist and source, which the wallpaper selector shows. Everything is stored in `~/.local/state/ii-hina/library.json`.
- **Wallpaper rotation** — Off by default. **Settings → Background** changes the wallpaper on a timer from a folder or from favorites, with colors following, and can pause while a window is fullscreen. The launcher action `nextwallpaper` switches right away.
- **Synced lyrics** — Off by default. The lyrics button in the media controls shows the current line, and marks each word as it's sung where a site has word timing. [LRCLIB](https://lrclib.net/), NetEase and QQ Music are compared, and the one whose timing the others agree with is used. Click the lyrics to try another site, scroll on them to shift the timing. While lyrics are on, the title and artist of the playing track are sent to these sites; **Settings → Services** turns each one on or off.
- **Phone** — With `kdeconnect` installed and a phone paired, the **Phone** quick toggle shows its battery and opens a panel with its notifications, file and clipboard sending, and ring. Add it from the right sidebar's edit mode.
- **Pinned clipboard** — Pin an entry in the clipboard search to keep it at the top, even after the clipboard history is wiped. Pins are stored unencrypted in `~/.local/state/ii-hina/clipboard-pins/`, readable only by your user.
- **Color styles** — **Settings → Quick** shows nine Matugen styles (balanced, muted, vibrant, monochrome and more) with the colors each gives for your wallpaper, plus dark and light mode. The choice applies to every themed app.
- **Comfort** — A text size slider and a **Less motion** switch that turns off shell and window animations.
- **Maintenance** — **Settings → Maintenance** saves your settings, favorites and to-do list to one file and restores them, checks for missing programs or stopped services, and shows what takes up space. `./setup doctor` runs the same check in a terminal.
- **Scenes** — Gaming, Study and Night buttons in the right sidebar set notifications, night light, power mode, glass and wallpaper together, and put everything back when turned off. Each can have a schedule in **Settings → Scenes**.
- **Automatic Gaming and day/night** — The Gaming scene can turn on by itself when a game starts, and wallpaper and light/dark colors can follow the time of day.
- **Typed events and focus stats** — Type "Dentist Friday 3pm" in the Events tab to add a local event with a reminder, and see your Pomodoro sessions for the last 7 days.
- **Lock screen extras** — Lyrics, the companion and your next event can show while locked. All are off by default.
- **Petals, screen filters and more** — Drifting petals or snow, color filters, timed silence, a Wi-Fi sharing code, a file shelf, pop-out windows and local screen time, built on ideas and code from [qscrow](https://github.com/ImmortalCrow/qscrow).
- **Depth effect, window switcher and more** — The wallpaper's character in front of the clock, Alt+Tab with previews, reopening closed windows, drawing on the screen, a timer, a record player and gentle reminders, built on ideas and code from [ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx).
- **Undo an update** — **Settings → Maintenance** can go back to the version before the last update. [CHANGELOG.md](CHANGELOG.md) lists what's new.
- **Desktop widgets** — **Settings → Widgets** has 19 to choose from: notes, to-do, calendar, timer, clocks, pictures and stickers, music bars, lyrics, a record player, countdowns to birthdays or exams, PC usage, batteries, and a small companion that sways to music and speaks up when a timer ends. Drag, resize, lock or line them up.
- **Window settings** — **Settings → Windows** changes gaps, corners, layout, blur, keyboard, mouse and touchpad without editing any files, with one button to go back.
- **Calendar events** — Add .ics files or private calendar links in **Settings → Services**. Days with events get a dot, an Events tab lists what's next, and reminders arrive before each event.
- **Screenshot history** — `Super+Print` shows recent saved screenshots to copy, edit, pin on top or send to your phone.
- **First-run tour** — Five short pages for language, wallpaper and colors, sidebars, optional features and shortcuts. Reopen it with `Super+Shift+Alt+/`.
- **Glass strength** — **Settings → Quick** has one slider for how solid the panels are, with a preview, and a **More readable** mode for busy wallpapers.
- **Skwd-wall** — Press `Super + Alt + W` to open the Skwd-wall wallpaper selector (`skwd wall toggle`). It browses `~/Pictures/ii-hina`, which the installer can fill with the wallpapers from `dots/Pictures/ii-hina` without overwriting existing files, and its external wallpaper command delegates to `switchwall.sh` so Matugen and all ii-hina app colors stay in sync.
- **Glass Quickshell UI** — The `ii-hina` Quickshell config renders frosted-glass panels with a bottom-anchored bar, Matugen-derived tints, soft sheen, and Hyprland backdrop blur. The left sidebar keeps Danbooru first, Translator second, and Wallpaper third (all enabled by default). The **Toggles** settings page controls those left-sidebar areas, the Danbooru rating gate, quick-toggle style/columns, and which quick toggles are available; disabled toggles are hidden from the right sidebar and its edit-mode choices, and can be restored there later. The right sidebar includes editable quick toggles, with Gooner mode available to silence notifications and mute audio temporarily, plus an Updates tile that checks the ii-hina repo for new commits every 15 minutes, installs them only when clicked, and shows `No update.` for four seconds when clicked with nothing to install.
- **Terminals & shell** — Kitty, Foot, Fish, Starship, and Fastfetch with the default ii-hina portrait (changeable from the Danbooru image context menu) and real image protocols (Kitty `kitty-direct`, Konsole and Foot Sixel) using `--pipe false`.
- **Apps & extras** — Matugen refreshes KDE/Dolphin colors (`kdeglobals` + `ii-hina-moonlight.colors`), Kate highlighting, Konsole, Spicetify `ii-hina`, Kvantum, wlogout, swaylock, Firefox `userChrome`/`userContent`, and the staged NightTab preset.
- **Wallpapers & lock screens** — Bundled 5K (5120×2160) default wallpaper, with Upscayl available for upscaling low-resolution images from the wallpaper switcher. Hyprlock uses the default wallpaper and receives Matugen colors; swaylock's config is Matugen-generated.

## Install

Requires **Hyprland 0.55+** with Lua config support, **Quickshell**, **Matugen**, **Upscayl**, and **Skwd-wall** (installed by `./setup install-deps` on supported distros). Run as a normal user — never with `root` or `sudo`.

```bash
git clone --recurse-submodules https://github.com/Hinatsumi98/ii-hina.git ~/ii-hina
cd ~/ii-hina
chmod +x ./setup
./setup install
```

The interactive installer and uninstaller use plain terminal menus (numbered toggles and text prompts). The installer lets you pick individual steps (or run all):

1. Install dependencies (including Matugen, Upscayl, and Skwd-wall)
2. Set up permissions, defaults, and services
3. Copy config files and extras

The copy step asks whether to include the bundled wallpapers. Pass `--with-wallpapers` or `--skip-wallpapers` to choose without being asked. The choice is remembered for later installs and for the Updates tile.

Common subcommands:

```bash
./setup install          # interactive installer
./setup install-deps     # dependencies only
./setup install-setups   # permissions/services only
./setup install-files    # config files only
./setup uninstall        # selective uninstaller
```

Installed extras include the `ii-hina` Quickshell config under `~/.config/quickshell/ii-hina/`, the single Matugen template set under `~/.config/matugen/templates/`, `~/.config/matugen/apply-matugen.sh`, generated app configs under `~/.config/matugen/generated/`, the Skwd-wall config under `~/.config/skwd-wall/`, the KDE color scheme, Konsole/Kate themes, Fastfetch, the Spicetify theme, Firefox user CSS, and the NightTab import preset staged at `~/.config/illogical-impulse/nighttab/ii-hina-moonlight.json`. Import it from NightTab's **Menu → Data → Restore** screen. The installer seeds the generated palette from the current/default wallpaper. Change the wallpaper from Quickshell (`Ctrl + Super + T`), Skwd-wall (`Super + Alt + W`), or a Danbooru/Wallpaper image's **Set as background** action to recolor all apps automatically; to regenerate colors from an image without changing the wallpaper, run:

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
| `Super + Shift + F` | File shelf |
| `Super + Shift + D` | Draw on the screen |
| `Super + Shift + Z` | Reopen the last closed window |
| `Alt + Tab` | Switch windows |
| `Super + Shift + O` | Pop out a window, or put it back |

## Credits & License

- Based on [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`illogical-impulse`), with [Quickshell](https://quickshell.outfoxxed.me/).
- Bundled default wallpaper: *Northern Twilight / 北国朝暮* by 乃乃 (pwboss, 2026.12). Artwork rights belong to their respective creators.
- The artists of the bundled wallpapers, and the projects some features come from, are listed in [CREDITS.md](CREDITS.md).
- Licensed under **GPL-3.0** — see [LICENSE](/LICENSE).
