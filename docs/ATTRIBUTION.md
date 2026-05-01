# Attribution

## Wallpapers

The three theme wallpapers (`wallpapers/midnight.png`, `day.png`, `night.png`)
are bundled directly in this repository, not fetched from upstream sources.
PNG metadata has been stripped via `oxipng --strip all` before commit.

The original source files were curated locally; their upstream provenance
could not be confirmed at packaging time. If you recognize one of these
images and have license concerns, please open an issue and we will replace
the file or remove the bundle.

If you redistribute this repository, you redistribute the wallpapers as
shipped. The maintainers of this repository do not warrant the upstream
license for these images — verify before re-redistributing.

## Color palette

[Catppuccin Mocha](https://github.com/catppuccin/catppuccin) — MIT.
Hex values reproduced under MIT terms.

## HyprPanel

The shipped `config/hyprpanel/` files describe a *user configuration* of
[HyprPanel](https://github.com/Jas-SinghFSU/HyprPanel) (MIT). The HyprPanel
application itself is not redistributed by this repository; users install it
via `paru -S hyprpanel-git` during `install.sh`.

## Historical base

Early versions of the kitty configuration and wallpaper layout in this rice's
ancestry were inspired by the broader Hyprland-rice ecosystem. The current
shipped tree is original work — the bar (HyprPanel rather than waybar), the
theme switcher and color system, and the installer are all written for this
project. No external dotfile repository's files are copied verbatim into this
repository.
