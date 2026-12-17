#!/bin/bash
# The touchpad scroll factor Cuore ships keeps the glide after a
# flick in programs that have one. 0.4 and lower cut it short (measured in
# Chromium on a ThinkPad touchpad); 1.0 was too fast.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

factor=$(awk '/touchpad = \{/ { inside = 1 } inside && /scroll_factor/ { gsub(/[^0-9.]/, "", $3); print $3; exit }' \
  "$ROOT/default/hypr/input.lua")
[[ -n $factor ]] || fail "the default input settings set a touchpad scroll factor"
awk -v f="$factor" 'BEGIN { exit !(f >= 0.5 && f <= 0.7) }' ||
  fail "the touchpad scroll factor keeps the glide without being too fast" "$factor"
pass "the default touchpad scroll factor keeps the glide"

# The example the user uncomments and the manual show the same value.
grep -q "^--       scroll_factor = $factor," "$ROOT/config/hypr/input.lua" ||
  fail "the user's example shows the default" "$(grep scroll_factor "$ROOT/config/hypr/input.lua")"
grep -q "scroll_factor = $factor," "$ROOT/manual/34-keyboard-mouse-trackpad.md" ||
  fail "the manual shows the default"
pass "the example and the manual show the default"
