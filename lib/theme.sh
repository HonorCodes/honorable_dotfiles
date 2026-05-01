# lib/theme.sh — theme-switcher install + systemd wiring.
# Requires lib/configs.sh.

# shellcheck shell=bash

install_theme_switcher() {
  local repo_root="$1"
  symlink_with_backup \
    "$repo_root/local/bin/theme-switcher" \
    "$HOME/.local/bin/theme-switcher"
  chmod +x "$repo_root/local/bin/theme-switcher"
}

install_systemd_units() {
  local repo_root="$1"
  symlink_with_backup \
    "$repo_root/systemd/user/theme-switcher.service" \
    "$HOME/.config/systemd/user/theme-switcher.service"
  symlink_with_backup \
    "$repo_root/systemd/user/theme-switcher.timer" \
    "$HOME/.config/systemd/user/theme-switcher.timer"
  systemctl --user daemon-reload
}

enable_theme_timer() {
  if ! command -v systemctl >/dev/null 2>&1; then
    warn "systemctl not found — skipping timer enable"
    return 0
  fi
  systemctl --user enable --now theme-switcher.timer
  ok "theme-switcher.timer enabled"
}

# Run theme-switcher once with reload to seed the user's actual time mode.
seed_theme() {
  if [[ -x "$HOME/.local/bin/theme-switcher" ]]; then
    "$HOME/.local/bin/theme-switcher" || warn "theme-switcher first-run failed"
  fi
}
