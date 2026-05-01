#!/usr/bin/env bats

setup() {
  cd "$BATS_TEST_DIRNAME/.."
  source lib/colors.sh
  source lib/prompt.sh
  source lib/configs.sh
  TMP="$(mktemp -d)"
}

teardown() {
  rm -rf "$TMP"
}

@test "symlink_with_backup creates fresh symlink" {
  echo content > "$TMP/src"
  symlink_with_backup "$TMP/src" "$TMP/dst"
  [ -L "$TMP/dst" ]
  [ "$(readlink "$TMP/dst")" = "$TMP/src" ]
}

@test "symlink_with_backup is idempotent on identical symlink" {
  echo content > "$TMP/src"
  ln -s "$TMP/src" "$TMP/dst"
  symlink_with_backup "$TMP/src" "$TMP/dst"
  [ -L "$TMP/dst" ]
}

@test "symlink_with_backup s skips" {
  echo old > "$TMP/dst"
  echo new > "$TMP/src"
  echo s | symlink_with_backup "$TMP/src" "$TMP/dst"
  [ ! -L "$TMP/dst" ]
  grep -q "^old$" "$TMP/dst"
}

@test "symlink_with_backup b backs up then links" {
  echo old > "$TMP/dst"
  echo new > "$TMP/src"
  echo b | symlink_with_backup "$TMP/src" "$TMP/dst"
  [ -L "$TMP/dst" ]
  ls "$TMP" | grep -q '^dst\.bak\.'
}
