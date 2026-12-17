#!/bin/bash
# Cuore's own screensaver animation (D86): every effect draws the screensaver
# text in the theme's red and exits by itself, and nothing uses ttfx any more.

source "$(dirname "$0")/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/home/.config/cuore/current/theme" "$tmp/home/.config/cuore/branding"
printf 'red = "#102030"\nbright_red = "#405060"\n' >"$tmp/home/.config/cuore/current/theme/colors.toml"
printf ' <3 cuore <3 \n  heartbeat\n' >"$tmp/home/.config/cuore/branding/screensaver.txt"

heartbeat() {
  HOME="$tmp/home" CUORE_PATH="$ROOT" timeout 30 "$ROOT/bin/cuore-heartbeat" --size 24x80 --fps 1000 "$@"
}

# The theme's red (16 32 48) and bright red (64 80 96); each effect reaches a
# known point between them: beat the red itself, reveal halfway to bright, and
# sweep the bright red at the centre of its band.
declare -A expected_colour=(
  [beat]=$'\033[38;2;16;32;48m'
  [reveal]=$'\033[38;2;40;56;72m'
  [sweep]=$'\033[38;2;64;80;96m'
)
for effect in beat reveal sweep; do
  out=$(heartbeat --effect "$effect") || fail "$effect runs and exits by itself"
  [[ $out == *"${expected_colour[$effect]}"* ]] || fail "$effect draws in the theme's colours"
  [[ $out == *$'\033[?25l'* ]] || fail "$effect hides the cursor"
  # Every character of the text is drawn at some point, whatever the effect.
  for ch in '<' 3 c u o r e h a t b; do
    [[ $out == *"$ch"* ]] || fail "$effect draws the screensaver text" "missing: $ch"
  done
  pass "$effect draws the screensaver text in the theme's colours and ends"
done

out=$(heartbeat --effect beat)
[[ $out == *$'\033[12;34H <3 cuore <3 '* ]] || fail "the text is centred on the screen" "$(printf '%q' "${out:0:200}")"
pass "the text is centred on the screen"

rm "$tmp/home/.config/cuore/branding/screensaver.txt"
out=$(heartbeat --effect beat) || fail "a missing screensaver text falls back to the logo"
first_logo_line=$(head -1 "$ROOT/logo.txt")
[[ $out == *"$first_logo_line"* ]] || fail "a missing screensaver text falls back to the logo"
pass "a missing screensaver text falls back to the logo"

set +e
heartbeat --effect fireworks >/dev/null 2>&1
status=$?
set -e
[[ $status == 2 ]] || fail "an unknown effect is a usage error" "exit $status"
pass "an unknown effect is a usage error"

hits=$(cd "$ROOT" && grep -rlw 'ttfx' bin default install config shell 2>/dev/null || true)
[[ -z $hits ]] || fail "nothing shipped uses ttfx" "$hits"
pass "nothing shipped uses ttfx"
