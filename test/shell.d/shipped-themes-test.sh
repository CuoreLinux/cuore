#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

keys=(accent selection muted background dark_background darker_background lighter_background
  foreground dark_foreground light_foreground bright_foreground red yellow green cyan blue magenta
  bright_red bright_yellow bright_green bright_cyan bright_blue bright_magenta)

for dir in "$ROOT"/themes/*/; do
  name=$(basename "$dir")
  colors="$dir/colors.toml"

  [[ -f $colors ]] || fail "$name has colors.toml"
  grep -qE '^mode = "(dark|light)"$' "$colors" || fail "$name says whether it is dark or light"
  for key in "${keys[@]}"; do
    grep -qE "^$key = \"#[0-9a-fA-F]{6}\"" "$colors" || fail "$name has a valid $key color"
  done

  shopt -s nullglob
  backgrounds=("$dir"/backgrounds/*.{png,jpg,jpeg,webp})
  shopt -u nullglob
  ((${#backgrounds[@]} > 0)) || fail "$name has at least one background"

  icons=$(tr -d '[:space:]' <"$dir/icons.theme")
  [[ $icons =~ ^Yaru(-[a-z]+)*$ ]] || fail "$name names a Yaru icon theme" "$icons"

  # Render every template the way cuore-theme-set does, in a throwaway HOME.
  home="$TMPDIR/$name"
  next="$home/.local/state/cuore/current/next-theme"
  mkdir -p "$next"
  cp -r "$dir"/. "$next"/
  HOME="$home" CUORE_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/cuore-theme-set-templates" >/dev/null 2>&1 ||
    fail "$name renders its templates"
  leftovers=$(grep -rIlE '\{\{[^}]*\}\}' "$next" || true)
  [[ -z $leftovers ]] || fail "$name renders with no placeholders left" "$leftovers"
done
pass "every shipped theme has complete colors, a background, an icon theme, and renders"

own="battito battito-light bosco cuore cuore-light glicine high-contrast-dark high-contrast-light laguna limone notte sabbia terracotta viola-blu"
for name in $own; do
  [[ -d $ROOT/themes/$name ]] || fail "Cuore's own theme $name ships"
done
pass "Cuore's own themes ship"

# Cuore ships only its own themes (D204): nothing else is in
# themes/, and no two themes share a background.
for dir in "$ROOT"/themes/*/; do
  [[ " $own " == *" $(basename "$dir") "* ]] || fail "only Cuore's own themes ship" "$(basename "$dir")"
done
shared=$(find "$ROOT/themes" -path '*/backgrounds/*' -type f -exec sha256sum {} + | awk '{ print $1 }' | sort | uniq -d)
[[ -z $shared ]] || fail "no two themes share a background" "$shared"
pass "only Cuore's own themes ship, each with its own background"

# Each drawn theme ships the four drawings `cuore theme make` knows, in the same
# order, so the background picker switches between them and the first has the
# same path in every theme (D181).
for name in battito battito-light bosco cuore cuore-light glicine laguna limone notte sabbia terracotta viola-blu; do
  [[ $(find "$ROOT/themes/$name/backgrounds" -type f -printf '%f\n' | sort | tr '\n' ' ') == "1-heart.jpg 2-dunes.jpg 3-beams.jpg 4-bloom.jpg " ]] ||
    fail "$name ships the four drawn backgrounds" "$(ls "$ROOT/themes/$name/backgrounds")"
done
if command -v magick >/dev/null; then
  for file in "$ROOT"/themes/*/backgrounds/[1-4]-{heart,dunes,beams,bloom}.jpg; do
    [[ $(magick identify -format '%wx%h' "$file") == 3840x2160 ]] || fail "$file is 3840x2160"
  done
  # The program still draws them: the same drawing, small, from the same colors.
  for style in heart dunes beams bloom; do
    "$ROOT/bin/cuore-theme-make" x --style "$style" --draw "$ROOT/themes/laguna/colors.toml" "$TMPDIR/$style.jpg" --draw-width 320
    [[ -s $TMPDIR/$style.jpg ]] || fail "cuore-theme-make draws the $style design"
  done
fi
pass "the drawn themes ship four backgrounds each"

# README says how many themes ship; keep it true.
count=$(find "$ROOT/themes" -mindepth 1 -maxdepth 1 -type d | wc -l)
grep -q "$count themes" "$ROOT/README.md" || fail "README names the number of themes ($count)"
pass "README names the number of themes"

# Themes made from a palette in branding/palettes are what tools/theme-from-base16 makes of it.
for palette in "$ROOT"/branding/palettes/*.toml; do
  name=$(basename "$palette" .toml)
  "$ROOT/tools/theme-from-base16" "$palette" | cmp -s - "$ROOT/themes/$name/colors.toml" ||
    fail "$name's colors.toml matches its palette"
done
pass "palette themes match tools/theme-from-base16"
