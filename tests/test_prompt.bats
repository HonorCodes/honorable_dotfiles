#!/usr/bin/env bats

setup() {
  cd "$BATS_TEST_DIRNAME/.."
  source lib/colors.sh
  source lib/prompt.sh
}

@test "ask_yn yes on 'y'" {
  run bash -c 'echo y | { source lib/colors.sh; source lib/prompt.sh; ask_yn "ok?"; }'
  [ "$status" -eq 0 ]
}

@test "ask_yn no on 'n'" {
  run bash -c 'echo n | { source lib/colors.sh; source lib/prompt.sh; ask_yn "ok?"; }'
  [ "$status" -eq 1 ]
}

@test "ask_yn default-y on empty input" {
  run bash -c 'echo "" | { source lib/colors.sh; source lib/prompt.sh; ask_yn "ok?" y; }'
  [ "$status" -eq 0 ]
}

@test "ask_text returns default on empty" {
  run bash -c \
    'echo "" | { source lib/colors.sh; source lib/prompt.sh; ask_text "name?" defaultval; } 2>/dev/null'
  [ "${lines[-1]}" = "defaultval" ]
}

@test "ask_3way echoes skip" {
  run bash -c \
    'echo s | { source lib/colors.sh; source lib/prompt.sh; ask_3way /etc/x; } 2>/dev/null'
  [ "${lines[-1]}" = "skip" ]
}

@test "ask_3way echoes backup" {
  run bash -c \
    'echo b | { source lib/colors.sh; source lib/prompt.sh; ask_3way /etc/x; } 2>/dev/null'
  [ "${lines[-1]}" = "backup" ]
}

@test "ask_3way echoes diff" {
  run bash -c \
    'echo d | { source lib/colors.sh; source lib/prompt.sh; ask_3way /etc/x; } 2>/dev/null'
  [ "${lines[-1]}" = "diff" ]
}
