# Install

Back to the [README](README.md), or see [the features](FEATURES.md) and [every keybind](KEYBINDS.md).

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

## After installing

Press `Super + /` to see the keybinds, or open [KEYBINDS.md](KEYBINDS.md). `Super + Shift + Alt + /` opens the first-run tour again.

If something looks wrong, run the health check. It only reads, and tells you what's missing:

```bash
./setup doctor
```

## Optional: the faster helper

Some scripts have a faster version written in Rust. If `cargo` is installed (`sudo pacman -S rust` on Arch), the installer and the Updates tile build it for you and put it in `~/.local/share/ii-hina/bin`. Without it, the normal scripts do the same work. To build it yourself:

```bash
bash ~/.config/quickshell/ii-hina/scripts/rust/build.sh
```

## Updating

Click the **Updates** tile in the right sidebar. It shows what's new before it installs anything, keeps the files you changed, and **Settings → Maintenance** can undo the last update.
