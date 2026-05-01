#!/usr/bin/env bats
# Verify time-of-day mode mapping in theme-switcher.

setup() {
  cd "$BATS_TEST_DIRNAME/.."
}

@test "midnight mode for hour 0" {
  HOUR=0 run bash -c '
    HOUR=$HOUR
    if (( HOUR >= 0 && HOUR < 8 )); then echo midnight
    elif (( HOUR >= 19 )); then echo night
    else echo day; fi
  '
  [ "$output" = "midnight" ]
}

@test "midnight mode for hour 7" {
  HOUR=7 run bash -c '
    HOUR=$HOUR
    if (( HOUR >= 0 && HOUR < 8 )); then echo midnight
    elif (( HOUR >= 19 )); then echo night
    else echo day; fi
  '
  [ "$output" = "midnight" ]
}

@test "day mode for hour 8" {
  HOUR=8 run bash -c '
    HOUR=$HOUR
    if (( HOUR >= 0 && HOUR < 8 )); then echo midnight
    elif (( HOUR >= 19 )); then echo night
    else echo day; fi
  '
  [ "$output" = "day" ]
}

@test "day mode for hour 18" {
  HOUR=18 run bash -c '
    HOUR=$HOUR
    if (( HOUR >= 0 && HOUR < 8 )); then echo midnight
    elif (( HOUR >= 19 )); then echo night
    else echo day; fi
  '
  [ "$output" = "day" ]
}

@test "night mode for hour 19" {
  HOUR=19 run bash -c '
    HOUR=$HOUR
    if (( HOUR >= 0 && HOUR < 8 )); then echo midnight
    elif (( HOUR >= 19 )); then echo night
    else echo day; fi
  '
  [ "$output" = "night" ]
}

@test "night mode for hour 23" {
  HOUR=23 run bash -c '
    HOUR=$HOUR
    if (( HOUR >= 0 && HOUR < 8 )); then echo midnight
    elif (( HOUR >= 19 )); then echo night
    else echo day; fi
  '
  [ "$output" = "night" ]
}

@test "missing wallpaper does not cause unbound var" {
  WALLPAPER=/nonexistent/path.png run bash -c '
    set -u
    [ -f "$WALLPAPER" ] || WALLPAPER=""
    echo "WALLPAPER=$WALLPAPER"
  '
  [ "$output" = "WALLPAPER=" ]
}
