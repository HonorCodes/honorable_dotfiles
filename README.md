<p align="center">
  <img src="assets/preview-night.png" alt="honorable_dotfiles" width="800">
</p>

<h1 align="center">honorable_dotfiles</h1>

<p align="center">
  A minimal Hyprland rice with a time-based three-mode theme system.
</p>

<p align="center">
  <a href="https://hyprland.org"><img src="https://img.shields.io/badge/Hyprland-rolling-cba6f7?style=flat-square"></a>
  <a href="https://archlinux.org"><img src="https://img.shields.io/badge/Arch--Linux-required-1793D1?style=flat-square&logo=arch-linux"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-a6e3a1?style=flat-square"></a>
</p>

---

## Three modes, one switch

<table>
  <tr>
    <td><img src="assets/preview-midnight.png" alt="Midnight"><br><b>Midnight</b> — 12am-8am — Frost Blue</td>
    <td><img src="assets/preview-day.png" alt="Day"><br><b>Day</b> — 8am-7pm — Pastel Green</td>
    <td><img src="assets/preview-night.png" alt="Night"><br><b>Night</b> — 7pm-12am — Pastel Purple</td>
  </tr>
</table>

A systemd timer flips the rice between three theme variants based on time of day. Wallpaper, panel, kitty, wofi, hyprlock, and hyprpaper all swap together in under a second.

## Stack

- **WM** [Hyprland](https://hyprland.org) · **Bar** [HyprPanel](https://github.com/Jas-SinghFSU/HyprPanel) · **Term** [Kitty](https://sw.kovidgoyal.net/kitty/)
- **Launcher** [Wofi](https://hg.sr.ht/~scoopta/wofi) · **Lock** Hyprlock · **Paper** Hyprpaper
- **Theme** [Catppuccin Mocha](https://catppuccin.com) base + custom 3-mode rotator
- **Font** JetBrainsMono Nerd Font

## Install

```bash
git clone https://github.com/HonorCodes/honorable_dotfiles.git
cd honorable_dotfiles
./install.sh
```

The installer is **interactive and gated**. Every group prompts before touching your system. Existing configs get a 3-way prompt: skip, backup-and-replace, or diff first.

<details>
<summary><b>What the installer does</b></summary>

1. Verifies you're on an Arch-like distro (pacman required)
2. Optionally runs `pacman -Syu`
3. Builds [paru](https://github.com/Morganamilo/paru) from source if missing
4. Installs core deps (Hyprland stack, Kitty, Wofi, fonts)
5. Symlinks configs into `~/.config/` (with backups)
6. Drops the theme switcher into `~/.local/bin/` and enables the systemd timer
7. Installs three bundled wallpapers into `~/Pictures/wallpapers/`
8. Optionally installs starship, atuin, fastfetch
9. Optionally patches your shell rc to wire up extras

Re-running is safe — every step is idempotent.

</details>

## Keybinds

<details>
<summary>Click to expand</summary>

| Key | Action |
|-----|--------|
| `Super + Return` | Open terminal (kitty) |
| `Super + R` | App launcher (wofi drun) |
| `Super + V` | Clipboard history (cliphist) |
| `Super + Q` | Close window |
| `Super + L` | Lock screen (hyprlock) |
| `Super + B` / `E` / `T` / `F` | Browser / file mgr / float toggle / fullscreen |
| `Super + 1..0` | Workspace 1..10 |
| `Super + Shift + 1..0` | Move window to workspace |
| `Super + arrows` | Focus direction |
| `Super + Shift + arrows` | Resize active |
| `Super + W` / `Shift+W` | Cycle workspace +/- |
| `Print` | Full screenshot → clipboard |
| `Super + Shift + S` | Region screenshot |
| `Super + Shift + P` | Active-window screenshot |
| `Super + Shift + E` | Open last screenshot in satty |
| `Super + Shift + M` | Open satty (annotate from clipboard) |
| Volume / brightness / media keys | Standard XF86 handlers |

</details>

## Customization

Per-host bits live at `~/.config/hypr/local.conf` (created by the installer, never tracked). Put your monitor layout, scaling, and any personal binds there — survives `git pull`.

```
# example ~/.config/hypr/local.conf
monitor = DP-1, 2560x1440@144, 0x0, 1
monitor = HDMI-A-1, 1920x1080@60, 2560x0, 1
```

Theme overrides: edit `~/.local/bin/theme-switcher` directly — the script is small and self-contained.

## Companion project

<table>
  <tr>
    <td width="120"><img src="https://raw.githubusercontent.com/HonorCodes/pillbox/main/assets/pillbox-logo.png" width="100"></td>
    <td>
      <b><a href="https://github.com/HonorCodes/pillbox">Pillbox</a></b> — Hyprland-native voice dictation powered by whisper.cpp. Pairs cleanly with this rice; auto-themes from your Hyprland color config.
    </td>
  </tr>
</table>

## Acknowledgments

- [Catppuccin](https://catppuccin.com) — base palette
- [JaKooLit](https://github.com/JaKooLit) and the broader Hyprland-rice community for installer patterns

## License

MIT — see [LICENSE](LICENSE).
