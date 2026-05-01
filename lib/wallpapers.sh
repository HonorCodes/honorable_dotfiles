# lib/wallpapers.sh — install bundled theme wallpapers into the user's
# Pictures dir. Wallpapers ship in <repo_root>/wallpapers/<mode>.png.
#
# Public entry point:
#   install_wallpapers <repo_root> <dest_dir>
#
# Required helpers (must be sourced before this file): info, ok, warn.

# shellcheck shell=bash

install_wallpapers() {
  local repo_root="$1" dest_dir="$2"
  mkdir -p "$dest_dir"

  local mode src dst
  for mode in midnight day night; do
    src="$repo_root/wallpapers/$mode.png"
    dst="$dest_dir/$mode.png"

    if [[ ! -f "$src" ]]; then
      warn "bundled wallpaper missing: $src — skipping"
      continue
    fi

    if [[ -f "$dst" ]] && cmp -s "$src" "$dst"; then
      info "wallpaper $mode: already in place"
      continue
    fi

    cp "$src" "$dst"
    ok "installed $mode wallpaper -> $dst"
  done
}
