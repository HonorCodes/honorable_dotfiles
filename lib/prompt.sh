# lib/prompt.sh — interactive prompts.
# Requires lib/colors.sh sourced first.

# shellcheck shell=bash

# ask_yn "Question" [default=n]
# Returns 0 for yes, 1 for no.
ask_yn() {
  local prompt="$1" default="${2:-n}" reply
  if [[ "$default" == "y" ]]; then
    printf '%s ?%s %s [Y/n] ' "$CYAN" "$RESET" "$prompt"
  else
    printf '%s ?%s %s [y/N] ' "$CYAN" "$RESET" "$prompt"
  fi
  read -r reply
  reply="${reply:-$default}"
  [[ "$reply" =~ ^[Yy]$ ]]
}

# ask_text "Question" "default"
# Echoes the user's answer (or the default if empty).
# Prompt is written to stderr so callers can capture the pure value.
ask_text() {
  local prompt="$1" default="$2" reply
  printf '%s ?%s %s [%s] ' "$CYAN" "$RESET" "$prompt" "$default" >&2
  read -r reply
  printf '%s\n' "${reply:-$default}"
}

# ask_3way "Path" — prompts s/b/d for skip/backup+replace/diff
# Echoes one of: skip | backup | diff
# Prompt is written to stderr so callers can capture the pure value.
ask_3way() {
  local path="$1" reply
  while true; do
    printf '%s ?%s %s exists. [s]kip / [b]ackup+replace / [d]iff first? ' \
      "$CYAN" "$RESET" "$path" >&2
    read -r reply
    case "$reply" in
      s | S | skip)
        printf 'skip\n'
        return 0
        ;;
      b | B | backup)
        printf 'backup\n'
        return 0
        ;;
      d | D | diff)
        printf 'diff\n'
        return 0
        ;;
      *) printf '  enter s, b, or d.\n' >&2 ;;
    esac
  done
}
