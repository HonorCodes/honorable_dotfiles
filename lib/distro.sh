# lib/distro.sh — distro guard + paru source-build.

# shellcheck shell=bash

require_arch_like() {
  if ! command -v pacman >/dev/null 2>&1; then
    err "pacman not found — this installer supports only Arch-like distros."
    err "See https://wiki.archlinux.org/title/Installation_guide"
    return 1
  fi
  ok "pacman detected"
}

install_paru_from_source() {
  if command -v paru >/dev/null 2>&1; then
    ok "paru already installed"
    return 0
  fi
  info "installing paru from source (the binary AUR package has been flaky)"
  sudo pacman -S --needed --noconfirm git base-devel
  local tmp
  tmp="$(mktemp -d)"
  git clone https://aur.archlinux.org/paru.git "$tmp/paru"
  (cd "$tmp/paru" && makepkg -si --noconfirm)
  rm -rf "$tmp"
  ok "paru installed"
}
