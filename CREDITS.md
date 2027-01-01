# Artwork credits

The wallpapers in `dots/Pictures/ii-hina/` belong to their artists and publishers. Artist names come from the pages linked below. Files with `_upscayl` in the name are upscaled copies of the same image.

If you know who drew the ones without an artist, or you made one of these and want it removed or credited differently, please open an issue.

| File | Artist | Source | Found on |
|---|---|---|---|
| `0650c3af31ce6c928d1f80310d98b60f` | mishima nina | [Source](https://x.com/m_nina_illust/status/2137300991888204219) | [Post](https://danbooru.donmai.us/posts/12872253) |
| `22e7085ce18fd1d5c42a87a835162bdf` | Official game art, *THE IDOLM@STER Million Live! Theater Days* (card 刑事のサガ　星井美希), © Bandai Namco Entertainment | [Source](https://mltd.matsurihi.me/cards/3530) | [Post](https://danbooru.donmai.us/posts/12872834) |
| `2bb2a893957012cb9df7d7e06789306b` | kungonmoy969 | [Source](https://x.com/Kungonmoy969/status/1520051336800501761) | [Post](https://danbooru.donmai.us/posts/12857344) |
| `be6fa534d3de5513c7a345f3126e51aa` | eraiviolett | [Source](https://x.com/EraiViolett/status/1536323960576610304) | [Post](https://danbooru.donmai.us/posts/12857369) |
| `c19ef0da89e913c102a4aea899ecc9ec` | hasune | [Source](https://x.com/madostaff/status/1857378011353665922) | [Post](https://danbooru.donmai.us/posts/12856083) |
| `wallhaven-6dry3q` | Melon | [Source](https://www.pixiv.net/en/artworks/121829774) | [Post](https://wallhaven.cc/w/6dry3q) |
| `wallhaven-eod5ow` | Original artist unknown, edited by RaidyHD | Not found | [Post](https://wallhaven.cc/w/eod5ow) |
| `wallhaven-yq3qjx` | wboss | [Source](https://www.pixiv.net/en/users/23291755) | [Post](https://wallhaven.cc/w/yq3qjx) |

## Desktop companion

The default companion (`dots/.config/quickshell/ii-hina/assets/images/companion.png`) is an original character drawn by a friend of Hinatsumi98 and included with their permission. The picture was modified with Gemini, then cropped for the desktop.

## Features from other projects

These came to ii-hina through [qscrow](https://github.com/ImmortalCrow/qscrow) by ImmortalCrow (GPL-3.0, like ii-hina), which credits the original ideas as listed.

| Feature | What was used | Original idea |
|---|---|---|
| Screen filters | The shader files, and how they're applied | [HyDE](https://github.com/HyDE-Project/HyDE) |
| Silence for a while | Adapted code | [Kazahana](https://github.com/NeshHari/Kazahana) |
| Wi-Fi sharing code | Adapted script | qscrow |
| Petals, leaves, snow, bubbles and fireflies | The idea and styles, with new code and drawings | [Kazahana](https://github.com/NeshHari/Kazahana) |
| File shelf | The idea, with new code | qscrow |
| Screen time | The idea, with new code | [end4-enhanced](https://github.com/rubberpirate/end4-enhanced) |
| Pop-out window | The idea, with new code | [Omarchy](https://github.com/omacom/omarchy) |
| World clock, device batteries, music bars, pictures and stickers, your own text, locking and lining up widgets | The ideas, with new code | qscrow |
| Windows settings page | The idea, with new code | qscrow |

These came from [ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx) by P3DROVFX (GPL-3.0), a fork of [ii-vynx](https://github.com/vaguesyntax/ii-vynx).

| Feature | What was used |
|---|---|
| Depth effect | Adapted script, with new code for the shell |
| Reopening closed windows | Adapted code |
| Window switcher, drawing on the screen, timer, network speed, reminders and public holidays | The ideas, with new code |
| Ring clock and clock in words | Adapted code |
| Record player, and the widgets in `background/widgets/desktop` | The ideas, with new code |
| The 159 widgets in `background/widgets/pack`, with their shaders, drawings of earbuds and option names | Their code, connected to ii-hina's own services |
| Arranging the desktop (Edit Mode) | The idea, with new code |

The depth effect downloads models only when asked: [IS-Net anime](https://github.com/SkyTNT/anime-segmentation) (Apache-2.0) and a general model, both from [rembg](https://github.com/danielgatis/rembg)'s releases, and [ONNX Runtime](https://github.com/microsoft/onnxruntime) (MIT). Public holidays come from [Nager.Date](https://date.nager.at).

## Icons, fonts and forecasts in the desktop widgets

ii-p3drovfx uses some fonts and pictures that can't be shared freely, so ii-hina has others in their place.

| What | Made by | License |
|---|---|---|
| Weather icons in `assets/icons/weather` | [Meteocons](https://github.com/basmilius/meteocons) by Bas Milius | [MIT](dots/.config/quickshell/ii-hina/assets/icons/weather/LICENSE) |
| Dotted font `Doto.ttf` | [The Doto Project Authors](https://github.com/oliverlalan/Doto) | [OFL-1.1](dots/.config/quickshell/ii-hina/assets/fonts/Doto-OFL.txt) |
| Digits `RocknRollOne-digits.ttf`, cut from RocknRoll One | [The RocknRoll Project Authors](https://github.com/fontworks-fonts/RocknRoll) | [OFL-1.1](dots/.config/quickshell/ii-hina/assets/fonts/RocknRollOne-OFL.txt) |
| Headphones, earbud and phone pictures | Drawn for ii-hina | GPL-3.0 |

Forecasts come from [Open-Meteo](https://open-meteo.com) (CC BY 4.0), only while a forecast widget is on.

## Faster helper

`scripts/rust/src/regions.rs` follows the selective search and graph segmentation code of [OpenCV](https://github.com/opencv/opencv_contrib)'s ximgproc module, by Maximilien Cuony (LTS2, EPFL), under the [3-clause BSD license](dots/.config/quickshell/ii-hina/scripts/rust/LICENSE-opencv). The libraries it's built with are listed in `scripts/rust/Cargo.toml` and come from [crates.io](https://crates.io).
