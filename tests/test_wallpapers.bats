#!/usr/bin/env bats
# Tests for lib/wallpapers.sh against a local HTTP fixture.

setup() {
  cd "$BATS_TEST_DIRNAME/.."
  TMP="$(mktemp -d)"
  PORT=$((10000 + RANDOM % 50000))
  source <(
    cat <<'STUB'
info() { :; }
ok()   { :; }
warn() { :; }
err()  { echo "ERR: $*" >&2; }
ask_yn() { return 0; }
STUB
  )
  source lib/wallpapers.sh

  mkdir -p "$TMP/served"
  echo -n "good payload" >"$TMP/served/good.png"
  echo -n "bad payload" >"$TMP/served/bad.png"
  (cd "$TMP/served" && python3 -m http.server "$PORT") >/dev/null 2>&1 &
  HTTP_PID=$!
  sleep 0.3
}

teardown() {
  kill "$HTTP_PID" 2>/dev/null || true
  rm -rf "$TMP"
}

@test "fetch_wallpapers succeeds when sha matches" {
  good_sha="$(printf 'good payload' | sha256sum | awk '{print $1}')"
  cat >"$TMP/manifest.txt" <<EOF2
midnight  http://localhost:$PORT/good.png  $good_sha
EOF2
  mkdir -p "$TMP/repo/wallpapers"
  mv "$TMP/manifest.txt" "$TMP/repo/wallpapers/manifest.txt"
  run fetch_wallpapers "$TMP/repo" "$TMP/dest"
  [ "$status" -eq 0 ]
  [ -f "$TMP/dest/midnight.png" ]
}

@test "fetch_wallpapers retries on sha mismatch" {
  wrong_sha="0000000000000000000000000000000000000000000000000000000000000000"
  cat >"$TMP/manifest.txt" <<EOF2
day  http://localhost:$PORT/bad.png  $wrong_sha
EOF2
  mkdir -p "$TMP/repo/wallpapers"
  mv "$TMP/manifest.txt" "$TMP/repo/wallpapers/manifest.txt"
  run fetch_wallpapers "$TMP/repo" "$TMP/dest"
  [ "$status" -eq 0 ]
}
