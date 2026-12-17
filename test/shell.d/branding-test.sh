#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

# The icon font is named for us, maps only private-use marks, and holds no trace
# of the upstream wordmark (its letters and ligature are gone).
font="$ROOT/default/fonts/cuore/cuore.ttf"
if grep -qai 'omarchy' "$font"; then
  fail "the icon font holds no upstream name"
fi
pass "the icon font holds no upstream name"

if command -v fc-scan >/dev/null; then
  [[ $(fc-scan --format '%{family}' "$font") == "cuore" ]] || fail "the icon font's family is cuore" "$(fc-scan --format '%{family}' "$font")"
  charset=$(fc-scan --format '%{charset}' "$font")
  [[ $charset == e900* ]] || fail "the icon font maps only private-use marks" "$charset"
  pass "the icon font is named cuore and maps only private-use marks"
fi

# Every logo image is rendered from branding/*.svg.
if command -v magick >/dev/null; then
  "$ROOT/tools/brand-assets" --check || fail "logo images match branding/*.svg"
  pass "logo images match branding/*.svg"
fi

# The terminal logos are the heart.
grep -q '▄██████▄     ▄██████▄' "$ROOT/icon.txt" || fail "icon.txt is the heart"
grep -q '▄██████▄     ▄██████▄' "$ROOT/logo.txt" || fail "logo.txt has the heart"
pass "the terminal logos are the heart"

# No upstream logo files remain under their old names.
[[ ! -e $ROOT/default/plymouth/logos/oma.png ]] || fail "the upstream plymouth logo is gone"
pass "the upstream plymouth logo is gone"

# Wallpapers that showed upstream's wordmark, its mark, or its codename are gone.
branded=$(find "$ROOT/themes" -path '*/backgrounds/*' \( -iname '*cuore*' -o -iname '*oma*' -o -iname '*quattro*' \) || true)
[[ -z $branded ]] || fail "no wallpaper shows upstream's branding" "$branded"
pass "no wallpaper shows upstream's branding"

# Upstream's community lives on its Discord; nothing should send users there.
invites=$(grep -rn 'discord\.gg/' "$ROOT/bin" "$ROOT/default" "$ROOT/shell" "$ROOT/install" "$ROOT/manual" || true)
[[ -z $invites ]] || fail "no Discord invite points at upstream's community" "$invites"
pass "no Discord invite points at upstream's community"

# No binary file (images, fonts) carries upstream's name, and the manual has no
# upstream screenshots; Cuore's own come from the VM.
named=$(cd "$ROOT" && git ls-files -z 2>/dev/null | xargs -0 file --mime-encoding -F $'\t' 2>/dev/null |
  awk -F'\t' '$2 ~ /binary/ {print $1}' | while IFS= read -r f; do grep -qai omarchy "$f" && echo "$f"; done || true)
[[ -z $named ]] || fail "no binary file carries upstream's name" "$named"
pass "no binary file carries upstream's name"
[[ ! -d $ROOT/manual/images ]] || fail "the manual carries no upstream screenshots"
pass "the manual carries no upstream screenshots"
