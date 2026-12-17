#!/bin/bash
# Cuore's themes share their background file names, and the link to
# the current background goes through the current theme. A switch to another
# theme must start at that theme's first background, not at its second; applying
# the same theme again still moves on to the next.

source "$(dirname "$0")/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

HOME="$tmp/home"
CURRENT_THEME_PATH="$HOME/.local/state/cuore/current/theme"
CURRENT_BACKGROUND_LINK="$HOME/.local/state/cuore/current/background"
mkdir -p "$CURRENT_THEME_PATH/backgrounds" "$HOME/.config/cuore/backgrounds"
for name in 1-heart 2-dunes 3-beams; do : >"$CURRENT_THEME_PATH/backgrounds/$name.jpg"; done

# The function as the command has it.
eval "$(sed -n '/^choose_theme_background() {$/,/^}$/p' "$ROOT/bin/cuore-theme-set")"
declare -F choose_theme_background >/dev/null || fail "cuore-theme-set has choose_theme_background"
grep -q '^PREVIOUS_THEME_NAME=.*theme\.name' "$ROOT/bin/cuore-theme-set" ||
  fail "the theme set before is read before the new name is stored"
read_line=$(grep -n '^PREVIOUS_THEME_NAME=' "$ROOT/bin/cuore-theme-set" | cut -d: -f1)
store_line=$(grep -n 'state/cuore/current/theme.name"$' "$ROOT/bin/cuore-theme-set" | grep -v PREVIOUS | cut -d: -f1 | tail -1)
((read_line < store_line)) || fail "the theme set before is read before the new name is stored"

chosen() {
  # shellcheck disable=SC2034 # read by the function taken from the command
  PREVIOUS_THEME_NAME=$1 THEME_NAME=$2
  choose_theme_background || fail "a background is found"
  basename "$CHOSEN_THEME_BACKGROUND"
}

ln -nsf "$CURRENT_THEME_PATH/backgrounds/1-heart.jpg" "$CURRENT_BACKGROUND_LINK"
[[ $(chosen cuore glicine) == 1-heart.jpg ]] || fail "another theme starts at its first background" "$(chosen cuore glicine)"
pass "a switch to another theme shows its first background"

[[ $(chosen glicine glicine) == 2-dunes.jpg ]] || fail "the same theme again moves to the next background" "$(chosen glicine glicine)"
pass "applying the same theme again moves to the next background"

rm -f "$CURRENT_BACKGROUND_LINK"
[[ $(chosen "" cuore) == 1-heart.jpg ]] || fail "a first theme starts at its first background"
pass "with no theme set before, the first background is shown"
