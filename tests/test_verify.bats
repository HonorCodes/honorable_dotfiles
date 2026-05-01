#!/usr/bin/env bats
# tests/test_verify.bats — exercise the blocklist grep on fixtures.

setup() {
  cd "$BATS_TEST_DIRNAME/.."
}

@test "verify.sh passes on the working tree" {
  run ./scripts/verify.sh
  [ "$status" -eq 0 ]
}

@test "blocklist catches a planted /home/honor" {
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  cp -r . "$tmp/clone"
  cd "$tmp/clone"
  printf 'leaked path: /home/honor/secret\n' > leaked.txt
  git add leaked.txt
  run ./scripts/verify.sh
  [ "$status" -ne 0 ]
  echo "$output" | grep -q 'blocklist hit'
}

@test "blocklist catches a planted ANTHROPIC_API_KEY" {
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  cp -r . "$tmp/clone"
  cd "$tmp/clone"
  printf 'export ANTHROPIC_API_KEY=oops\n' > leaked.sh
  git add leaked.sh
  run ./scripts/verify.sh
  [ "$status" -ne 0 ]
}
