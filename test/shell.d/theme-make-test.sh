#!/bin/bash
# `cuore theme make` builds a complete theme from one color or from
# a picture. Everything lands in a throwaway folder.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

command -v python3 >/dev/null || {
  echo "skip - python3 is not installed"
  exit 0
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
themes="$tmp/themes"

make_theme() { CUORE_PATH="$ROOT" "$ROOT/bin/cuore-theme-make" "$@" --dir "$themes"; }

# WCAG contrast ratio of two #rrggbb colors, as in high-contrast-test.sh.
contrast() {
  awk -v a="$1" -v b="$2" '
    function channel(h,   v) {
      v = index("0123456789abcdef", substr(h, 1, 1)) * 16 - 16 + index("0123456789abcdef", substr(h, 2, 1)) - 1
      v /= 255
      return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ^ 2.4
    }
    function lum(c) {
      c = tolower(substr(c, 2))
      return 0.2126 * channel(substr(c, 1, 2)) + 0.7152 * channel(substr(c, 3, 2)) + 0.0722 * channel(substr(c, 5, 2))
    }
    BEGIN {
      x = lum(a); y = lum(b)
      if (x < y) { t = x; x = y; y = t }
      printf "%.2f\n", (x + 0.05) / (y + 0.05)
    }'
}
color() { sed -nE "s/^$1 = \"(#[0-9a-f]{6})\"$/\1/p" "$2"; }

keys=(accent selection muted background dark_background darker_background lighter_background
  foreground dark_foreground light_foreground bright_foreground red yellow orange green cyan blue magenta brown
  bright_red bright_yellow bright_green bright_cyan bright_blue bright_magenta)
text_keys=(foreground dark_foreground light_foreground bright_foreground muted accent
  red yellow orange green cyan blue magenta brown
  bright_red bright_yellow bright_green bright_cyan bright_blue bright_magenta)

# The whole of what makes a theme usable, for one made theme.
check_theme() { # name, mode
  local dir="$themes/$1" colors="$themes/$1/colors.toml" key ratio
  grep -qx "mode = \"$2\"" "$colors" || fail "$1 is a $2 theme" "$(grep '^mode' "$colors")"
  for key in "${keys[@]}"; do
    [[ -n $(color "$key" "$colors") ]] || fail "$1 has a valid $key color"
  done
  for key in "${text_keys[@]}"; do
    ratio=$(contrast "$(color "$key" "$colors")" "$(color background "$colors")")
    awk -v r="$ratio" 'BEGIN { exit !(r >= 4.5) }' || fail "$1: $key is readable on the background" "$ratio"
  done
  for key in foreground accent; do
    ratio=$(contrast "$(color "$key" "$colors")" "$(color selection "$colors")")
    awk -v r="$ratio" 'BEGIN { exit !(r >= 4.5) }' || fail "$1: $key is readable on the selection" "$ratio"
  done
  # Only the Yaru variants that exist (yaru-icon-theme), not any name like them.
  local icons
  icons=$(tr -d '[:space:]' <"$dir/icons.theme")
  case $icons in
  Yaru | Yaru-dark) ;;
  Yaru-blue | Yaru-magenta | Yaru-olive | Yaru-prussiangreen | Yaru-purple | Yaru-red | Yaru-sage | Yaru-wartybrown | Yaru-yellow) ;;
  Yaru-blue-dark | Yaru-magenta-dark | Yaru-olive-dark | Yaru-prussiangreen-dark | Yaru-purple-dark | Yaru-red-dark | Yaru-sage-dark | Yaru-wartybrown-dark | Yaru-yellow-dark) ;;
  *) false ;;
  esac ||
    fail "$1 names a Yaru icon theme that exists" "$icons"

  # It renders every template, the way cuore-theme-set does.
  local home="$tmp/home-$1" next="$tmp/home-$1/.local/state/cuore/current/next-theme"
  mkdir -p "$next"
  cp -r "$dir"/. "$next"/
  HOME="$home" CUORE_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/cuore-theme-set-templates" >/dev/null 2>&1 ||
    fail "$1 renders its templates"
  [[ -z $(grep -rIlE '\{\{[^}]*\}\}' "$next" || true) ]] || fail "$1 renders with no placeholders left"
}

if command -v magick >/dev/null; then
  # From one color: the hard ones included (near white, near black, grey, a
  # yellow that is hard to read on white).
  n=0
  for accent in '#e5677a' '#3a8fd9' '#5f8f4a' '#f2c230' '#7d4fd1' '#6b6b6b' '#ffffff' '#000000' '#00ffff' '#ff0000'; do
    for mode in dark light; do
      n=$((n + 1))
      # Drawn small here; the full size is checked once below.
      make_theme "made-$n" --color "$accent" "--$mode" --draw-width 384 >/dev/null ||
        fail "a theme is made from $accent ($mode)"
      check_theme "made-$n" "$mode"
      [[ $(find "$themes/made-$n/backgrounds" -type f -printf '%f\n' | sort | tr '\n' ' ') == "1-heart.jpg 2-dunes.jpg 3-beams.jpg 4-bloom.jpg " ]] ||
        fail "$accent ($mode) has the four drawn backgrounds" "$(ls "$themes/made-$n/backgrounds")"
    done
  done
  make_theme full --color '#e5677a' --style dunes >/dev/null
  [[ $(find "$themes/full/backgrounds" -type f -printf '%f\n' | sort | tr '\n' ' ') == "1-dunes.jpg 2-heart.jpg 3-beams.jpg 4-bloom.jpg " ]] ||
    fail "the chosen design comes first" "$(ls "$themes/full/backgrounds")"
  for file in "$themes"/full/backgrounds/*.jpg; do
    [[ $(magick identify -format '%wx%h' "$file") == 3840x2160 ]] || fail "$file is 3840x2160"
  done
  # A soft gradient rendered with 8 bits is flat bands with steps between them,
  # which a large screen shows. In a banded picture next to no pixel
  # differs from its neighbour (under 0.12 of them in the drawings shipped
  # before); with the finish's grain close to half do. Checked in a smooth part
  # of each design, at full size and in a small drawing.
  for file in "$themes"/full/backgrounds/*.jpg "$themes"/made-1/backgrounds/*.jpg; do
    width=$(magick identify -format '%w' "$file")
    differing=$(magick "$file" -gravity NorthWest -crop "$((width / 6))x$((width / 12))+$((width / 20))+$((width / 20))" +repage \
      \( +clone -roll +1+0 \) -compose Difference -composite -colorspace Gray -threshold 0 -format '%[fx:mean]' info:)
    awk -v d="$differing" 'BEGIN { exit !(d > 0.3) }' || fail "$file has no flat bands" "neighbouring pixels that differ: $differing"
  done
  status=0
  make_theme odd --color '#e5677a' --style spirals >/dev/null 2>&1 || status=$?
  [[ $status != 0 && ! -e $themes/odd ]] || fail "an unknown design is refused"
  pass "a theme made from a color is complete, readable and has the four drawn backgrounds"

  [[ $(color accent "$themes/made-1/colors.toml") != "$(color accent "$themes/made-3/colors.toml")" ]] ||
    fail "different colors give different themes"
  make_theme again --color '#e5677a' --draw-width 384 >/dev/null
  cmp -s "$themes/again/colors.toml" <(sed '1s/made-1/again/' "$themes/made-1/colors.toml") ||
    fail "the same color gives the same palette"
  pass "the palette follows the color, and is the same each time"

  # From a picture: the colors come from it, and it becomes the background.
  magick -size 400x250 gradient:'#0b3d4a-#e8892f' "$tmp/dusk.png"
  magick -size 400x250 xc:'#eef3f7' -fill '#2f6fb0' -draw 'circle 200,125 200,40' "$tmp/day.png"
  magick -size 400x250 xc:gray50 "$tmp/grey.png"
  make_theme dusk --image "$tmp/dusk.png" >/dev/null
  check_theme dusk dark
  make_theme day --image "$tmp/day.png" >/dev/null
  check_theme day light
  make_theme grey --image "$tmp/grey.png" >/dev/null
  [[ -f $themes/dusk/backgrounds/1-dusk.jpg && -f $themes/day/backgrounds/1-day.jpg ]] ||
    fail "the picture becomes the theme's background"
  make_theme day-dark --image "$tmp/day.png" --dark >/dev/null
  check_theme day-dark dark
  pass "a theme made from a picture is complete, readable and uses the picture"

  # A picture's name is a path, never one of ImageMagick's special forms.
  status=0
  make_theme sneaky --image 'label:hello' >/dev/null 2>&1 || status=$?
  [[ $status == 1 && ! -e $themes/sneaky ]] || fail "a picture that is not a file is refused"
  pass "only a real file is read as a picture"
else
  echo "skip - ImageMagick is not installed: backgrounds not drawn"
fi

# What it refuses, and what it never touches.
refused() { # description, then arguments
  local description=$1 status=0
  shift
  make_theme "$@" >/dev/null 2>&1 || status=$?
  [[ $status != 0 ]] || fail "$description"
}
refused "a name with a space or capitals is refused" 'Bad Name' --color '#e5677a'
refused "a name that climbs out of the folder is refused" '../escape' --color '#e5677a'
refused "the name of a theme Cuore ships is refused" notte --color '#e5677a'
refused "a color that is not #rrggbb is refused" plain --color red
refused "a missing picture is refused" plain --image "$tmp/none.png"
refused "a color and a picture together are refused" plain --color '#e5677a' --image "$tmp/none.png"
[[ ! -e $tmp/escape && ! -e $themes/plain ]] || fail "a refused theme leaves nothing behind"
mkdir -p "$themes/mine"
echo keep >"$themes/mine/colors.toml"
refused "a theme that exists is not replaced without --force" mine --color '#e5677a'
refused "--force does not replace a theme this command did not make" mine --color '#e5677a' --force
[[ $(cat "$themes/mine/colors.toml") == keep ]] || fail "the user's own theme is untouched"
[[ -z $(find "$themes" -maxdepth 1 -name '.*' -not -name '.' | head -n 1) ]] || fail "no work folder is left behind"
pass "bad names, shipped names and the user's own themes are refused"

# The guided way: with no arguments it asks, through gum, and shows the four
# drawings in a picture picker. Both are fakes here that answer from a list.
if command -v magick >/dev/null; then
  fakes="$tmp/fakes"
  mkdir -p "$fakes"
  cat >"$fakes/gum" <<'FAKE'
#!/bin/bash
# Answers come from $GUM_ANSWERS, one line each; "NO" declines a confirm.
echo "gum $*" >>"$GUM_LOG"
answer=$(head -n 1 "$GUM_ANSWERS")
sed -i 1d "$GUM_ANSWERS"
[[ $answer == NO ]] && exit 1
[[ $1 == confirm ]] || printf '%s\n' "$answer"
FAKE
  cat >"$fakes/cuore-menu-images" <<'FAKE'
#!/bin/bash
# Pick the drawing named in $PICK from the folder the guide drew into.
folder="${*: -1}"
ls "$folder" >"$PICKER_SAW"
find "$folder" -name "*-$PICK.jpg" -print
FAKE
  cat >"$fakes/cuore-file-select" <<'FAKE'
#!/bin/bash
# The desktop file chooser: $CHOOSER is the file picked, "none" a closed
# window, "broken" a chooser that could not run.
echo "$*" >"$CHOOSER_SAW"
case $CHOOSER in
none) exit 1 ;;
broken) exit 2 ;;
*) echo "$CHOOSER" ;;
esac
FAKE
  chmod +x "$fakes/gum" "$fakes/cuore-menu-images" "$fakes/cuore-file-select"
  guided() { # answers...
    printf '%s\n' "$@" >"$tmp/answers"
    : >"$tmp/gum.log"
    GUM_ANSWERS="$tmp/answers" GUM_LOG="$tmp/gum.log" PICKER_SAW="$tmp/picker" CHOOSER_SAW="$tmp/chooser" PATH="$fakes:$PATH" \
      CUORE_PATH="$ROOT" "$ROOT/bin/cuore-theme-make" --dir "$themes" --draw-width 320
  }

  PICK=beams guided "My Theme!" "A color" "Sky  #3a8fd9" "Light" NO >/dev/null || fail "the guided way makes a theme"
  check_theme my-theme light
  [[ $(color accent "$themes/my-theme/colors.toml") == "$(color accent "$themes/made-4/colors.toml")" ]] ||
    fail "the guided theme has the color picked"
  [[ -f $themes/my-theme/backgrounds/1-beams.jpg ]] || fail "the design picked from the pictures comes first" \
    "$(ls "$themes/my-theme/backgrounds")"
  [[ $(tr '\n' ' ' <"$tmp/picker") == "1-heart.jpg 2-dunes.jpg 3-beams.jpg 4-bloom.jpg " ]] ||
    fail "the picker is shown the four drawings" "$(cat "$tmp/picker")"

  PICK=none guided typed "A color" "Another color" "nope" "5f8f4a" "Dark" "dunes" NO >/dev/null ||
    fail "the guided way takes a typed color and a design by name"
  check_theme typed dark
  [[ -f $themes/typed/backgrounds/1-dunes.jpg ]] || fail "a design chosen by name comes first"

  CHOOSER="$tmp/dusk.png" PICK=heart guided notte photo "A picture" "Match the picture" NO >/dev/null ||
    fail "the guided way asks again after a shipped theme's name, and takes a picture"
  check_theme photo dark
  [[ -f $themes/photo/backgrounds/1-photo.jpg ]] || fail "the guided picture is the background"
  grep -q -- '--extensions jpg jpeg png webp' "$tmp/chooser" || fail "the file chooser shows pictures only" "$(cat "$tmp/chooser")"

  status=0
  CHOOSER=none PICK=heart guided closed "A picture" >/dev/null 2>&1 || status=$?
  [[ $status == 130 && ! -e $themes/closed ]] || fail "closing the file chooser makes nothing" "$status"
  CHOOSER=broken PICK=heart guided by-path "A picture" "$tmp/none.png" "$tmp/day.png" "Light" NO >/dev/null ||
    fail "with no working file chooser the path is typed, and asked again when wrong"
  check_theme by-path light

  status=0
  PICK=heart guided mine >/dev/null 2>&1 || status=$?
  [[ $status != 0 && $(cat "$themes/mine/colors.toml") == keep ]] || fail "the guided way leaves the user's own theme alone"
  status=0
  PICK=heart guided my-theme NO >/dev/null 2>&1 || status=$?
  [[ $status == 130 && -f $themes/my-theme/backgrounds/1-beams.jpg ]] || fail "declining to replace keeps the earlier theme" "$status"
  pass "with no arguments it asks for name, color or picture, mode and design"
fi

if command -v magick >/dev/null; then
  make_theme made-1 --color '#3a8fd9' --force --draw-width 384 >/dev/null || fail "--force replaces a theme this command made"
  [[ $(color accent "$themes/made-1/colors.toml") == "$(color accent "$themes/made-3/colors.toml")" ]] ||
    fail "the replaced theme has the new color"
  pass "--force replaces a theme made earlier"
fi
