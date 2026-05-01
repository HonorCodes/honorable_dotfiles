#!/usr/bin/env bats
# Tests for lib/wallpapers.sh against fake bundle dirs.

setup() {
  cd "$BATS_TEST_DIRNAME/.."
  TMP="$(mktemp -d)"
  source <(cat <<'STUB'
info() { :; }
ok()   { :; }
warn() { echo "WARN: $*" >&2; }
STUB
)
  source lib/wallpapers.sh

  mkdir -p "$TMP/repo/wallpapers"
  echo -n "midnight bytes" > "$TMP/repo/wallpapers/midnight.png"
  echo -n "day bytes"      > "$TMP/repo/wallpapers/day.png"
  echo -n "night bytes"    > "$TMP/repo/wallpapers/night.png"
}

teardown() {
  rm -rf "$TMP"
}

@test "install_wallpapers copies all three modes" {
  run install_wallpapers "$TMP/repo" "$TMP/dest"
  [ "$status" -eq 0 ]
  [ -f "$TMP/dest/midnight.png" ]
  [ -f "$TMP/dest/day.png" ]
  [ -f "$TMP/dest/night.png" ]
  [ "$(cat "$TMP/dest/midnight.png")" = "midnight bytes" ]
}

@test "install_wallpapers is idempotent on identical files" {
  install_wallpapers "$TMP/repo" "$TMP/dest"
  before="$(stat -c %Y "$TMP/dest/midnight.png")"
  sleep 1
  install_wallpapers "$TMP/repo" "$TMP/dest"
  after="$(stat -c %Y "$TMP/dest/midnight.png")"
  [ "$before" = "$after" ]
}

@test "install_wallpapers skips missing source with warning" {
  rm "$TMP/repo/wallpapers/day.png"
  run install_wallpapers "$TMP/repo" "$TMP/dest"
  [ "$status" -eq 0 ]
  [ -f "$TMP/dest/midnight.png" ]
  [ ! -f "$TMP/dest/day.png" ]
  [ -f "$TMP/dest/night.png" ]
  echo "$output" | grep -q "WARN: bundled wallpaper missing"
}

@test "install_wallpapers overwrites differing destination" {
  echo -n "stale content" > "$TMP/dest/midnight.png" 2>/dev/null || \
    { mkdir -p "$TMP/dest"; echo -n "stale content" > "$TMP/dest/midnight.png"; }
  install_wallpapers "$TMP/repo" "$TMP/dest"
  [ "$(cat "$TMP/dest/midnight.png")" = "midnight bytes" ]
}
