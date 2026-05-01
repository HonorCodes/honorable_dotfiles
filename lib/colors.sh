# lib/colors.sh — ANSI helpers shared across the installer.

# shellcheck shell=bash

if [[ -t 1 ]]; then
  RED=$'\033[0;31m'
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[1;33m'
  BLUE=$'\033[0;34m'
  CYAN=$'\033[0;36m'
  BOLD=$'\033[1m'
  DIM=$'\033[2m'
  RESET=$'\033[0m'
else
  RED=''
  GREEN=''
  YELLOW=''
  BLUE=''
  # shellcheck disable=SC2034
  CYAN=''
  BOLD=''
  # shellcheck disable=SC2034
  DIM=''
  RESET=''
fi

info() { printf '%s::%s %s\n' "$BLUE" "$RESET" "$*"; }
ok() { printf '%s ✓%s %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%s !%s %s\n' "$YELLOW" "$RESET" "$*"; }
err() { printf '%s ✗%s %s\n' "$RED" "$RESET" "$*" >&2; }
header() { printf '\n%s%s%s\n' "$BOLD" "$*" "$RESET"; }
