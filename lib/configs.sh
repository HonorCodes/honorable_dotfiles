# lib/configs.sh — symlink + 3-way prompt + local.conf overlay.
# Requires lib/colors.sh, lib/prompt.sh.

# shellcheck shell=bash

# Symlinks <src> to <dst>. If <dst> exists:
#   - 3-way prompt: skip / backup+replace / diff first
# Backups go to <dst>.bak.<ISO_TIMESTAMP>.
symlink_with_backup() {
  local src="$1" dst="$2"
  if [[ ! -e "$dst" ]]; then
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    ok "linked $dst -> $src"
    return 0
  fi
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    info "already linked: $dst"
    return 0
  fi

  local choice
  choice="$(ask_3way "$dst")"
  case "$choice" in
    skip) info "skipped $dst" ;;
    backup) _do_backup_then_link "$src" "$dst" ;;
    diff)
      diff -u "$dst" "$src" || true
      if ask_yn "Apply backup+replace now?"; then
        _do_backup_then_link "$src" "$dst"
      else
        info "skipped $dst"
      fi
      ;;
  esac
}

_do_backup_then_link() {
  local src="$1" dst="$2"
  local stamp
  stamp="$(date +%Y-%m-%dT%H-%M-%S)"
  local bak="$dst.bak.$stamp"
  mv "$dst" "$bak"
  ln -s "$src" "$dst"
  ok "backed up to $bak; linked $dst -> $src"
}

# Generates ~/.config/hypr/local.conf from interactive prompts.
write_local_overlay() {
  local target="$HOME/.config/hypr/local.conf"
  if [[ -f "$target" ]]; then
    info "local overlay already exists: $target (untouched)"
    return 0
  fi
  mkdir -p "$(dirname "$target")"

  info "Detected monitors:"
  hyprctl monitors -j 2>/dev/null \
    | jq -r '.[] | "  \(.name)  \(.width)x\(.height)@\(.refreshRate)"' \
    || echo "  (none — running outside Hyprland session)"

  local mon scale
  mon="$(ask_text "Primary monitor name" ",preferred,auto,1")"
  scale="$(ask_text "Display scale" "1")"

  cat >"$target" <<OVR
# ~/.config/hypr/local.conf — per-host overrides written by install.sh
# Edit freely. Survives \`git pull\` (never tracked, never overwritten).

monitor = $mon
\$scale  = $scale
OVR
  ok "wrote $target"
}
