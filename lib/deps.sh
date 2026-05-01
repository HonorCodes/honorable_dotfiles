# lib/deps.sh — package install lists.

# shellcheck shell=bash

# Pacman official-repo deps required by the kept hyprland.conf binds.
HARD_DEPS_PACMAN=(
  hyprland hyprlock hyprpaper kitty wofi yazi
  grim slurp satty wl-clipboard cliphist brightnessctl
  pipewire wireplumber playerctl jq
  ttf-jetbrains-mono-nerd
)

# AUR deps (require paru).
HARD_DEPS_AUR=(
  hyprpanel-git
  zen-browser-bin
)

# Optional extras (per-tool gated y/N).
EXTRAS=(
  starship
  atuin
  fastfetch
)

install_hard_deps() {
  info "installing official-repo deps..."
  sudo pacman -S --needed --noconfirm "${HARD_DEPS_PACMAN[@]}"
  info "installing AUR deps via paru..."
  paru -S --needed --noconfirm "${HARD_DEPS_AUR[@]}"
  ok "hard deps installed"
}

install_extras_interactive() {
  for pkg in "${EXTRAS[@]}"; do
    if ask_yn "Install $pkg?"; then
      sudo pacman -S --needed --noconfirm "$pkg"
      ok "$pkg installed"
    else
      info "skipping $pkg"
    fi
  done
}
