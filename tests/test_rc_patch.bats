#!/usr/bin/env bats

setup() {
  cd "$BATS_TEST_DIRNAME/.."
  source lib/colors.sh
  source lib/rc_patch.sh
  TMP="$(mktemp -d)"
  HOME="$TMP" SHELL=/usr/bin/bash
  export HOME SHELL
}

teardown() {
  rm -rf "$TMP"
}

@test "first apply appends marker block" {
  echo "# pre-existing rc" > "$HOME/.bashrc"
  apply_marker_block
  grep -q '>>> honorable_dotfiles >>>' "$HOME/.bashrc"
  grep -q '<<< honorable_dotfiles <<<' "$HOME/.bashrc"
  grep -q '^# pre-existing rc' "$HOME/.bashrc"
}

@test "second apply replaces in-place (no duplication)" {
  apply_marker_block
  apply_marker_block
  count="$(grep -c '>>> honorable_dotfiles >>>' "$HOME/.bashrc")"
  [ "$count" -eq 1 ]
}

@test "preserves user content outside the block" {
  cat > "$HOME/.bashrc" <<'RC'
export FOO=bar
alias ll='ls -la'
RC
  apply_marker_block
  grep -q '^export FOO=bar$' "$HOME/.bashrc"
  grep -q "^alias ll=" "$HOME/.bashrc"
}

@test "zsh path is selected when SHELL=zsh" {
  SHELL=/usr/bin/zsh export SHELL
  apply_marker_block
  [ -f "$HOME/.zshrc" ]
  grep -q 'starship init zsh' "$HOME/.zshrc"
}
