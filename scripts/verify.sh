#!/usr/bin/env bash
# scripts/verify.sh — pre-push quality gates.
#
# Order of checks:
#   1. blocklist grep (PII, secrets, machine-specific paths)
#   2. shellcheck on every *.sh + executable scripts
#   3. shfmt -d dry-run for consistent formatting
#   4. trivy fs scan (secret + misconfig)

set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

red() { printf '\033[31m%s\033[0m\n' "$*" >&2; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }
bold() { printf '\033[1m%s\033[0m\n' "$*"; }

fail=0

bold "==> 1/4: blocklist grep"
BLOCKLIST=(
  '/home/honor'
  '/home/gruffelf'
  'gruffelf'
  'reverie'
  'trevor.forbes'
  'honor.codes'
  'ANTHROPIC_API_KEY'
  'OPENAI_API_KEY'
  'GEMINI_API_KEY'
  'github-pat'
  'mcp-auth-token'
  'gemini-api-key'
  'openai-api-key'
  'claude-notify-bot-token'
  'BEGIN .* PRIVATE KEY'
  'BEGIN OPENSSH PRIVATE KEY'
  '\.ssh/'
  '\.aws/'
  '\.gnupg/'
)
mapfile -t TRACKED < <(git ls-files)
for pattern in "${BLOCKLIST[@]}"; do
  hits=$(
    printf '%s\n' "${TRACKED[@]}" \
      | xargs -I{} grep -HnE -- "$pattern" {} 2>/dev/null \
      | grep -v '^scripts/verify.sh:' \
      | grep -v '^tests/fixtures/dirty/' \
      | grep -v '^tests/test_verify.bats:' \
      || true
  )
  if [[ -n "$hits" ]]; then
    printf '%s\n' "$hits"
    red "blocklist hit: $pattern"
    fail=1
  fi
done
[[ $fail -eq 0 ]] && green "ok"

bold "==> 2/4: shellcheck"
mapfile -t SH_FILES < <(
  git ls-files '*.sh' '*.bash' \
    'install.sh' '.githooks/*' 'local/bin/*' 'scripts/*' 2>/dev/null \
    | sort -u
)
if [[ ${#SH_FILES[@]} -gt 0 ]]; then
  if shellcheck "${SH_FILES[@]}"; then
    green "ok"
  else
    red "shellcheck failed"
    fail=1
  fi
fi

bold "==> 3/4: shfmt -d"
if [[ ${#SH_FILES[@]} -gt 0 ]]; then
  if shfmt -d -i 2 -ci -bn "${SH_FILES[@]}" 2>&1; then
    green "ok"
  else
    red "shfmt diff present (run: shfmt -w -i 2 -ci -bn <files>)"
    fail=1
  fi
else
  green "ok"
fi

bold "==> 4/4: trivy fs"
if trivy fs --scanners secret,misconfig \
  --severity HIGH,CRITICAL --exit-code 1 .; then
  green "ok"
else
  red "trivy reported HIGH/CRITICAL findings"
  fail=1
fi

if [[ $fail -ne 0 ]]; then
  red "verify.sh: FAILED"
  exit 1
fi
green "verify.sh: all gates passed"
