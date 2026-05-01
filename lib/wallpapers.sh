# lib/wallpapers.sh — fetch + verify the three theme wallpapers.
#
# Public entry point:
#   fetch_wallpapers <repo_root> <dest_dir>
#
# Reads <repo_root>/wallpapers/manifest.txt, downloads each URL into
# <dest_dir>/<mode>.png, verifies sha256, retries once on mismatch,
# and prompts the user to skip if retry also fails.
#
# Required helpers (must be sourced before this file): info, ok, warn, err, ask_yn.

# shellcheck shell=bash

# Download <url> to <dest>. Returns 0 on success, 1 on transport error.
_curl_to() {
  local url="$1" dest="$2"
  curl -fsSL --retry 2 --retry-delay 2 -o "$dest" "$url"
}

# Verify <file> matches <expected_sha256>. Returns 0 on match.
_verify_sha() {
  local file="$1" expected="$2"
  local actual
  actual="$(sha256sum "$file" | awk '{print $1}')"
  [[ "$actual" == "$expected" ]]
}

fetch_wallpapers() {
  local repo_root="$1" dest_dir="$2"
  local manifest="$repo_root/wallpapers/manifest.txt"
  mkdir -p "$dest_dir"

  while read -r mode url sha; do
    [[ -z "$mode" || "$mode" == \#* ]] && continue
    local out="$dest_dir/$mode.png"

    if [[ -f "$out" ]] && _verify_sha "$out" "$sha"; then
      info "wallpaper $mode: already present + verified"
      continue
    fi

    info "fetching $mode wallpaper..."
    if ! _curl_to "$url" "$out"; then
      warn "download failed for $mode; retrying..."
      sleep 2
      _curl_to "$url" "$out" || {
        err "could not download $mode wallpaper after retry"
        if ! ask_yn "Skip $mode wallpaper and continue?"; then
          return 1
        fi
        continue
      }
    fi

    if ! _verify_sha "$out" "$sha"; then
      warn "sha256 mismatch for $mode; retrying once..."
      rm -f "$out"
      _curl_to "$url" "$out" || {
        err "retry download failed"
        return 1
      }
      if ! _verify_sha "$out" "$sha"; then
        err "sha256 still mismatched for $mode"
        if ! ask_yn "Keep mismatched file anyway?"; then
          rm -f "$out"
          continue
        fi
      fi
    fi

    ok "wallpaper $mode verified"
  done <"$manifest"
}
