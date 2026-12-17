#!/bin/bash
# The high-contrast themes (D143): every text color at least 7:1 (WCAG AAA), the
# shell sections they replace still match the template's keys, solid borders and
# opaque windows, and the text size left to the user.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

template="$ROOT/default/themed/shell.toml.tpl"

# WCAG contrast ratio of two #rrggbb colors, to two decimals.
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

# The keys of one section of a TOML file, commented-out keys included.
section_keys() {
  awk -v section="$1" '
    /^\[[^]]+\][[:space:]]*$/ { inside = ($0 == "[" section "]"); next }
    inside && match($0, /^(#[[:space:]]*)?[a-z-]+[[:space:]]*=/) {
      key = substr($0, RSTART, RLENGTH); sub(/^#[[:space:]]*/, "", key); sub(/[[:space:]]*=$/, "", key); print key
    }' "$2" | sort -u
}

text_keys=(foreground dark_foreground light_foreground bright_foreground muted accent
  red yellow orange green cyan blue magenta brown
  bright_red bright_yellow bright_green bright_cyan bright_blue bright_magenta)

for theme in high-contrast-dark high-contrast-light; do
  dir="$ROOT/themes/$theme"
  colors="$dir/colors.toml"
  [[ -f $colors ]] || fail "$theme ships"

  for background in background lighter_background; do
    for key in "${text_keys[@]}"; do
      ratio=$(contrast "$(color "$key" "$colors")" "$(color "$background" "$colors")")
      awk -v r="$ratio" 'BEGIN { exit !(r >= 7) }' ||
        fail "$theme: $key on $background is at least 7:1" "$ratio:1"
    done
  done
  ratio=$(contrast "$(color foreground "$colors")" "$(color selection "$colors")")
  awk -v r="$ratio" 'BEGIN { exit !(r >= 7) }' || fail "$theme: text on the selection is at least 7:1" "$ratio:1"

  # The selected row: the accent on the background tinted with the selected
  # fill (the emoji and clipboard grids show the cursor only as that fill).
  fill=$(awk '/^selected-background-alpha/ { print $3; exit }' "$dir/shell.menu.toml")
  awk -v a="$fill" 'BEGIN { exit !(a >= 0.1) }' || fail "$theme: the selected row has a visible fill" "$fill"
  tinted=$(awk -v bg="$(color background "$colors")" -v fg="$(color foreground "$colors")" -v a="$fill" '
    function h(x) { return index("0123456789abcdef", tolower(x)) - 1 }
    function c(s, i) { return h(substr(s, i, 1)) * 16 + h(substr(s, i + 1, 1)) }
    BEGIN { printf "#%02x%02x%02x\n", c(bg,2)+(c(fg,2)-c(bg,2))*a+0.5, c(bg,4)+(c(fg,4)-c(bg,4))*a+0.5, c(bg,6)+(c(fg,6)-c(bg,6))*a+0.5 }')
  ratio=$(contrast "$(color accent "$colors")" "$tinted")
  awk -v r="$ratio" 'BEGIN { exit !(r >= 7) }' || fail "$theme: the selected row's text is at least 7:1" "$ratio:1"

  for override in "$dir"/shell.*.toml; do
    section=$(basename "$override" .toml)
    section=${section#shell.}
    [[ $(head -n 1 "$override") == "[$section]" ]] || fail "$theme: shell.$section.toml starts with its section"
    [[ $(section_keys "$section" "$override") == "$(section_keys "$section" "$template")" ]] ||
      fail "$theme: shell.$section.toml has the template's keys" \
        "$(diff <(section_keys "$section" "$template") <(section_keys "$section" "$override") || true)"
    ! grep -q '{{' "$override" || fail "$theme: shell.$section.toml has no placeholders"
    ! grep -qE '^background-alpha *= *0' "$override" || fail "$theme: shell.$section.toml has a solid background"
  done
  [[ ! -e $dir/shell.font.toml && ! -e $dir/shell.toml ]] ||
    fail "$theme leaves the text size alone (no shell.toml or shell.font.toml)"

  grep -qx '    border_size = 3,' "$dir/hyprland.lua" || fail "$theme: window borders are 3 pixels"
  grep -qF 'o.window(".*", { opacity = "1 1" })' "$dir/hyprland.lua" || fail "$theme: windows are opaque"

  # Rendered the way cuore-theme-set does: the overrides land, the font section stays.
  home="$tmp/$theme"
  next="$home/.local/state/cuore/current/next-theme"
  mkdir -p "$next"
  cp -r "$dir"/. "$next"/
  HOME="$home" CUORE_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/cuore-theme-set-templates" >/dev/null 2>&1 ||
    fail "$theme renders"
  [[ $(awk '/^\[menu\]/ { m = 1 } m && /^selected-border-alpha/ { print $3; exit }' "$next/shell.toml") == 1.0 ]] ||
    fail "$theme: the rendered menu marks the selected row with a solid border"
  [[ $(awk '/^\[menu\]/ { m = 1 } m && /^selected-border-width/ { print $3; exit }' "$next/shell.toml") -ge 2 ]] ||
    fail "$theme: the rendered menu's selected-row outline is drawn (width 2 or more)"
  font_size() { awk '/^\[font\]/ { f = 1 } f && /^base-size/ { print $3; exit }' "$1"; }
  [[ $(font_size "$next/shell.toml") == "$(font_size "$template")" ]] ||
    fail "$theme: the rendered text size is the default"
done
pass "the high-contrast themes are at least 7:1, solid and opaque, and leave the text size alone"
