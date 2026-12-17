#!/bin/bash
# The touchpad scrolls naturally by default and Trigger > Toggle > Natural
# Scrolling switches that off (D185); the three-finger workspace swipe is off by
# default and switched on from the same menu (D180). Each is a Hyprland toggle: a file in default/hypr/toggles that cuore-hyprland-toggle copies into
# the user's state folder, where default/hypr/toggles.lua loads it.

source "$(dirname "$0")/base-test.sh"

input="$ROOT/default/hypr/input.lua"
menu="$ROOT/default/cuore/cuore-menu.jsonc"

grep -qE '^\s*natural_scroll = true,' "$input" || fail "the touchpad scrolls naturally by default"
! grep -qE '^    natural_scroll' "$input" || fail "the scroll wheel is left alone by default"
! grep -qE '^hl\.gesture\(.*direction = "(horizontal|left|right)"' "$input" || fail "no sideways swipe by default"

for flag in ordinary-scroll workspace-swipe; do
  [[ -f $ROOT/default/hypr/toggles/$flag.lua ]] || fail "the $flag toggle exists"
  grep -qF "\"action\":\"cuore-hyprland-toggle $flag\"" "$menu" || fail "the menu switches $flag"
done
grep -qF '"checked":"cuore-hyprland-toggle-enabled workspace-swipe"' "$menu" || fail "the menu shows whether the swipe is on"
# Natural Scrolling is ticked while the ordinary-scroll toggle is absent.
grep -qF '"label":"Natural Scrolling","when":"cuore-hw-touchpad","checked":"! cuore-hyprland-toggle-enabled ordinary-scroll"' "$menu" ||
  fail "Natural Scrolling is ticked by default, on computers with a touchpad"
[[ ! -e $ROOT/default/hypr/toggles/natural-scroll.lua ]] || fail "the old on switch is gone"
grep -qF 'toggles/hypr/natural-scroll.lua' "$ROOT"/migrations/1795108881.sh || fail "the old switch's file is cleared from installed systems"

# Run each toggle with a fake hl that prints what it was given.
if command -v lua >/dev/null; then
  run_toggle() {
    lua - "$ROOT/default/hypr/toggles/$1.lua" <<'LUA'
local function dump(t, prefix)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys)
  for _, k in ipairs(keys) do
    local v = t[k]
    if type(v) == "table" then dump(v, prefix .. k .. ".") else print(prefix .. k .. "=" .. tostring(v)) end
  end
end
hl = {
  config = function(t) dump(t, "") end,
  gesture = function(g) print("gesture " .. g.fingers .. " " .. g.direction .. " " .. tostring(g.action)) end,
}
dofile(arg[1])
LUA
  }
  scroll=$(run_toggle ordinary-scroll) || fail "the ordinary-scroll toggle runs"
  [[ $scroll == "input.touchpad.natural_scroll=false" ]] || fail "the switch changes the touchpad only" "$scroll"
  swipe=$(run_toggle workspace-swipe) || fail "the workspace-swipe toggle runs"
  [[ $swipe == "gesture 3 horizontal workspace" ]] || fail "three fingers sideways change workspace" "$swipe"
fi

# cuore-hyprland-toggle copies the file in and takes it out again.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home"
printf '#!/bin/bash\nexit 0\n' >"$tmp/bin/hyprctl"
chmod +x "$tmp/bin/hyprctl"
state="$tmp/home/.local/state/cuore/toggles/hypr/workspace-swipe.lua"
run() { HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$tmp/bin:$ROOT/bin:$PATH" "$@"; }

run cuore-hyprland-toggle-enabled workspace-swipe && fail "the swipe starts off"
[[ $(run cuore-hyprland-toggle workspace-swipe) == on ]] || fail "the first toggle turns it on"
cmp -s "$state" "$ROOT/default/hypr/toggles/workspace-swipe.lua" || fail "turning it on copies the toggle"
run cuore-hyprland-toggle-enabled workspace-swipe || fail "the menu sees it on"
[[ $(run cuore-hyprland-toggle workspace-swipe) == off ]] || fail "the second toggle turns it off"
[[ ! -e $state ]] || fail "turning it off removes the toggle"

pass "the touchpad scrolls naturally, the workspace swipe is off, and both switch from the menu"
