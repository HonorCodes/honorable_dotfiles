# lib/rc_patch.sh — idempotent marker-block patch into ~/.zshrc or ~/.bashrc.

# shellcheck shell=bash

readonly RC_BLOCK_START='# >>> honorable_dotfiles >>>'
readonly RC_BLOCK_END='# <<< honorable_dotfiles <<<'

# detect_rc — echoes the path to the user's rc file.
detect_rc() {
  case "$(basename "${SHELL:-bash}")" in
    zsh) printf '%s\n' "$HOME/.zshrc" ;;
    bash) printf '%s\n' "$HOME/.bashrc" ;;
    *) printf '%s\n' "$HOME/.bashrc" ;;
  esac
}

# rc_block_text <shell>
rc_block_text() {
  local shell="$1"
  cat <<EOF2
$RC_BLOCK_START
[ -d "\$HOME/.local/bin" ] && case ":\$PATH:" in
  *":\$HOME/.local/bin:"*) ;;
  *) export PATH="\$HOME/.local/bin:\$PATH" ;;
esac
command -v starship  >/dev/null && eval "\$(starship init $shell)"
command -v atuin     >/dev/null && eval "\$(atuin init $shell)"
command -v fastfetch >/dev/null && fastfetch
$RC_BLOCK_END
EOF2
}

# apply_marker_block — idempotent: replaces existing block, or appends.
apply_marker_block() {
  local rc
  rc="$(detect_rc)"
  local shell_name
  shell_name="$(basename "${SHELL:-bash}")"
  [[ "$shell_name" != "zsh" && "$shell_name" != "bash" ]] && shell_name="bash"

  local block
  block="$(rc_block_text "$shell_name")"
  touch "$rc"

  if grep -qF "$RC_BLOCK_START" "$rc"; then
    awk -v start="$RC_BLOCK_START" -v end="$RC_BLOCK_END" -v block="$block" '
      $0 == start { in_block=1; print block; next }
      in_block && $0 == end { in_block=0; next }
      !in_block { print }
    ' "$rc" >"$rc.new" && mv "$rc.new" "$rc"
    ok "replaced honorable_dotfiles block in $rc"
  else
    printf '\n%s\n' "$block" >>"$rc"
    ok "appended honorable_dotfiles block to $rc"
  fi
}
