#!/usr/bin/env bash
# honorable_dotfiles — interactive installer for Arch-like systems.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
LOG="/tmp/honorable_dotfiles_install_$(date +%Y-%m-%dT%H-%M-%S).log"
exec > >(tee -a "$LOG") 2>&1

# shellcheck source=lib/colors.sh
# shellcheck disable=SC1091  # dynamic $REPO_ROOT expansion prevents static path resolution
source "$REPO_ROOT/lib/colors.sh"
# shellcheck source=lib/prompt.sh
# shellcheck disable=SC1091
source "$REPO_ROOT/lib/prompt.sh"
# shellcheck source=lib/distro.sh
# shellcheck disable=SC1091
source "$REPO_ROOT/lib/distro.sh"
# shellcheck source=lib/deps.sh
# shellcheck disable=SC1091
source "$REPO_ROOT/lib/deps.sh"
# shellcheck source=lib/configs.sh
# shellcheck disable=SC1091
source "$REPO_ROOT/lib/configs.sh"
# shellcheck source=lib/theme.sh
# shellcheck disable=SC1091
source "$REPO_ROOT/lib/theme.sh"
# shellcheck source=lib/wallpapers.sh
# shellcheck disable=SC1091
source "$REPO_ROOT/lib/wallpapers.sh"
# shellcheck source=lib/rc_patch.sh
# shellcheck disable=SC1091
source "$REPO_ROOT/lib/rc_patch.sh"

phase_0_preflight() {
  header "Phase 0 — pre-flight"
  require_arch_like || exit 1
  info "Will set up: hyprland stack, kitty, wofi, theme-switcher, optional extras."
  info "Each group will prompt before changes. Existing configs get skip/backup/diff."
  if ! ask_yn "Proceed?" y; then
    info "User declined; exiting."
    exit 0
  fi
  sudo -v
}

phase_1_system_prep() {
  header "Phase 1 — system prep (gated)"
  if ask_yn "Run pacman -Syu now?" n; then
    sudo pacman -Syu --noconfirm
  fi
  install_paru_from_source
}

phase_2_hard_deps() {
  header "Phase 2 — hard deps (gated)"
  if ! ask_yn "Install core packages?" y; then
    err "core packages required; aborting."
    exit 1
  fi
  install_hard_deps
}

phase_3_configs() {
  header "Phase 3 — configs (gated, per-file 3-way prompt)"
  for d in hypr hyprpanel kitty wofi theme; do
    symlink_with_backup \
      "$REPO_ROOT/config/$d" \
      "$HOME/.config/$d"
  done
  write_local_overlay
}

phase_4_theme() {
  header "Phase 4 — theme switcher (gated)"
  if ! ask_yn "Install theme switcher + systemd timer?" y; then
    info "skipping theme phase"
    return 0
  fi
  install_theme_switcher "$REPO_ROOT"
  install_systemd_units "$REPO_ROOT"
  install_wallpapers "$REPO_ROOT" "$HOME/Pictures/wallpapers" \
    || warn "wallpaper install encountered errors"
  seed_theme
  enable_theme_timer
}

phase_5_extras() {
  header "Phase 5 — optional extras"
  install_extras_interactive
}

phase_6_rc_patch() {
  header "Phase 6 — rc patch"
  if ! ask_yn "Patch ~/.zshrc or ~/.bashrc with marker block?" y; then
    info "skipping rc patch"
    return 0
  fi
  apply_marker_block
}

phase_7_summary() {
  header "Phase 7 — summary"
  info "log: $LOG"
  info "local overlay: ~/.config/hypr/local.conf"
  info "next: log out and re-enter Hyprland for full effect."
  info "companion: https://github.com/HonorCodes/pillbox"
}

main() {
  phase_0_preflight
  phase_1_system_prep || warn "phase 1 had errors"
  phase_2_hard_deps
  phase_3_configs || warn "phase 3 had errors"
  phase_4_theme || warn "phase 4 had errors"
  phase_5_extras || warn "phase 5 had errors"
  phase_6_rc_patch || warn "phase 6 had errors"
  phase_7_summary
}

main "$@"
