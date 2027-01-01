# Changelog

What's new in each version of ii-hina, newest first. The Updates tile shows the new entries before it installs them.

## 1.7.2

- **Privacy:** requests to Danbooru, Wallhaven, Konachan and the lyrics sites no longer include the name and address of this project. They use a general name instead, so those sites can't tell which desktop you use from it.

## 1.7.1

- **Security:** a link, album art address or picture name with an apostrophe in it could run a command on your PC. It could come from a copied link shown in the clipboard search, from the music a website plays, or from a wallpaper's file name. They're no longer read as commands. Please update.

## 1.7.0

- **Faster helper:** some scripts have a second version in Rust that gives the same results. Finding areas for a screenshot, finding a calm spot for a widget, reading text colors for the screen translator, saving Hyprland settings, the PC usage numbers and wallpaper thumbnails use it.
- It's optional and built on your PC: the installer and the Updates tile do it when Rust is installed, which takes a minute or two and downloads a few libraries from crates.io. Without it, the scripts work as before.
- This update can't build it by itself, because the old updater runs it. Do it once with `bash ~/.config/quickshell/ii-hina/scripts/rust/build.sh`. The health check tells you if it's missing.
- **Thumbnails:** folders with spaces in their name work in the wallpaper selector, and the progress bar moves with the faster helper.

## 1.6.1

A check of everything, on a real desktop.

- **Left sidebar:** the first time it was opened after starting, everything froze for about three seconds and it didn't show up. It opens right away now.
- **Downloads:** pictures from Danbooru are saved in `~/Pictures/Danbooru`. Wallhaven and Konachan still save in `~/Pictures/ii-hina`. Pictures you already have stay where they are.
- **Wallpaper selector:** it showed the home folder when there was no `~/Pictures/Wallpapers`. It opens `~/Pictures/ii-hina` then, and has a shortcut to the Danbooru folder.
- **Cheatsheet:** the last columns aren't cut off anymore.
- **Music:** the wavy progress bar and the large music widget use far less of the processor.
- **Widgets:** two clocks were in the list twice. If you used the old ones, they're moved to the new ones in the same place. About 60 options that did nothing are gone, and the temperature no longer shows two degree signs.
- Opening a picture's page no longer moves the mouse to the browser.
- The widget list no longer covers the bar while arranging the desktop.

## 1.6.0

Mostly from [ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx), credited in CREDITS.md.

- **Arrange the desktop:** right-click the desktop, press `Super + Shift + W`, or use Settings → Widgets. Drag widgets to move them, drag the corner to resize, and add, copy, line up or remove them right on the screen. They stick to each other and the screen edges, and every change can be undone.
- **159 more desktop widgets,** for 178 in total: clocks, weather and forecasts, calendars, music players, photos, batteries, PC usage, notes and to-do, water, screen time, countdowns and your phone. All are off until you add them, each has its own options, and you can have more than one of the same.
- All of them can share one color style and background strength, and each can also show on the lock screen.
- The clock, weather, lyrics, countdowns, record player and companion can be resized now too.
- Forecast widgets ask Open-Meteo for the weather in your city, only while one is on.
- **Documentation:** the README is shorter. Features, installing and keybinds each have their own page, and [KEYBINDS.md](KEYBINDS.md) lists every shortcut, including the ones inside panels.

## 1.5.2

- **Installer:** installs `grim` and `libnotify`, which drawings, screenshots and notifications need, on Arch, Fedora, Gentoo and Nix. If you update instead of reinstalling, `./setup doctor` tells you if anything is missing.
- Reinstalling keeps what you picked in Settings → Windows, and reloads a running shell once everything is copied.
- The uninstaller can remove the depth effect's download and, only if you pick it yourself, your own ii-hina data.
- The health check also finds mistakes in Hyprland's settings and a missing depth effect download.

## 1.5.1

- New features now show up right after an update. If something from 1.4 or 1.5 is missing after this one, press `Ctrl + Super + R` once to restart the shell.

## 1.5.0

More from [ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx) and [qscrow](https://github.com/ImmortalCrow/qscrow), credited in CREDITS.md.

- **Settings → Widgets** is a new page with every desktop widget in one place. The clock, weather, lyrics, countdowns, record player and companion moved there from Background.
- **13 new desktop widgets**, all off until you turn them on: note, to-do, calendar, timer, clock in words, ring clock, world clock, picture or sticker, your own text, music bars, PC usage, batteries and screen time. Each can be resized, and you can lock them in place or line them up on a grid.
- **Settings → Windows** is a new page for gaps, borders, corners, window layout, blur, shadows, keyboard, mouse, touchpad and refresh rate. Changes apply right away, stay after Gaming mode, and one button goes back to the defaults.

## 1.4.0

Ideas and code from [ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx), credited in CREDITS.md.

- **Depth effect:** the character in your wallpaper stands in front of the clock. It needs a download of about 250 MB, which only starts when you ask for it (Settings → Background).
- **Switch windows:** hold `Alt` and press `Tab` to pick a window by its preview.
- **Reopen a closed window:** `Super + Shift + Z` brings back the last one, in the same place.
- **Draw on the screen:** pen, highlighter, arrows and boxes over everything (`Super + Shift + D`).
- **Timer:** a countdown next to Pomodoro and Stopwatch.
- **Record player:** a spinning record on the desktop while music plays (Settings → Background).
- **Reminders for you:** take a break, drink water and go to bed (Settings → Interface).
- **Public holidays** in the calendar and **network speed** in the bar (Settings → Services).

## 1.3.2

- Updates reload the shell once every file is in place, so new features show up without a restart.

## 1.3.1

- Typing "Friday 3pm" on a Friday now means today if 3pm is still ahead, and "next Friday" means next week.
- Small grey text is brighter in dark mode, so it stays readable over bright wallpapers.
- The README has a gallery.

## 1.3.0

Ideas and code from [qscrow](https://github.com/ImmortalCrow/qscrow), credited in CREDITS.md. Everything new is off until you use it.

- **Petals and snow:** sakura, leaves, snow, bubbles or fireflies drifting over the wallpaper (Settings → Background).
- **Screen filters:** paper, warm, extra dim, vivid, grayscale, old TV and inverted (Settings → Interface).
- **Silence for a while:** right-click the notification bell for 30 minutes, 1 hour, 2 hours or until 7:00.
- **Share Wi-Fi:** the Wi-Fi window can show a code for phones to scan.
- **File shelf:** put files aside and drag them out somewhere else (`Super + Shift + F`).
- **Pop-out window:** a small window that follows you to every workspace (`Super + Shift + O`).
- **Screen time:** how long you used each app today, kept only on your PC (Timer → Stats).
- New tiles for petals, screen filters and the shelf can be added in the right sidebar's edit mode.

## 1.2.0

- **Add events by typing:** "Dentist Friday 3pm" or "Gym every Monday 18:00" in the right sidebar's Events tab. They stay on your PC and remind you like other events.
- **Focus stats:** the Timer tab shows your focus sessions for today and the last 7 days.
- **Companion moods:** music notes, Zzz at night, and a drop of sweat when the battery is low. You can choose a picture for each.
- **Companion talks more:** greetings, events, countdowns and finished downloads, plus your own lines (Settings → Background).
- **Lock screen extras:** lyrics, the companion and your next event, each with its own switch (Settings → Interface).
- **Light mode:** glass is less see-through, so text is easier to read.

## 1.1.0

- **Go back:** Settings → Maintenance can return to the version you had before the last update.
- **Automatic Gaming scene:** turns on when a game starts and off when you quit (Settings → Scenes).
- **Day and night:** a different wallpaper and light or dark colors by time of day (Settings → Background).
- **Scenes** can also switch between light and dark colors.
- **Light mode:** readable dimmed text in terminals, and visible highlights and disabled text in Qt apps, Firefox and the logout screen.
- **Smaller download:** the two biggest wallpapers went from 75 MB to 5 MB.

## 1.0.0

- Color styles, light mode, text size and less motion.
- Backup and restore, health check and storage view.
- Gaming, Study and Night scenes.
- Desktop lyrics, countdowns and a companion.
- Calendar events with reminders, screenshot history and a first-run tour.
