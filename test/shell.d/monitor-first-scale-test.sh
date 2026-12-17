#!/bin/bash
# A screen seen for the first time gets a scale from its size and
# resolution, so an external screen does not simply inherit the laptop's.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home/.config/hypr"
lua="$tmp/home/.config/hypr/monitors.lua"

cat >"$tmp/bin/hyprctl" <<'SH'
#!/bin/bash
if [[ $1 == monitors ]]; then
  cat "$FAKE_MONITORS"
elif [[ $1 == eval ]]; then
  printf '%s\n' "$2" >>"$FAKE_EVAL"
else
  exit 1
fi
SH
chmod +x "$tmp/bin/hyprctl"
screen() { # name description width height millimetres scale
  printf '{"name":"%s","description":"%s","focused":false,"disabled":false,"width":%s,"height":%s,"physicalWidth":%s,"physicalHeight":0,"refreshRate":60.0,"scale":%s,"x":0,"y":0,"transform":0}' "$@"
}
screens() {
  local IFS=,
  printf '[%s]' "$*" >"$tmp/monitors"
}
run() {
  rm -f "$tmp/eval"
  HOME="$tmp/home" XDG_STATE_HOME="$tmp/home/.local/state" FAKE_MONITORS="$tmp/monitors" FAKE_EVAL="$tmp/eval" \
    PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-hyprland-monitor-scaling" new-screens
}
default_file() {
  cat >"$lua" <<'LUA'
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })
LUA
}
scale_given() { sed -nE "s/.*output = \"$1\".*scale = ([0-9.]+) .*/\\1/p" "$lua" | tail -n 1; }

laptop=$(screen eDP-1 "Laptop panel" 1920 1080 310 1.6)

# A 27 inch 2560x1440 screen that came up at the laptop's 1.6.
default_file
screens "$laptop" "$(screen HDMI-A-1 "Dell U2715H" 2560 1440 600 1.6)"
run
[[ $(scale_given HDMI-A-1) == 1 ]] || fail "a 27 inch 1440p screen starts at 1" "$(cat "$lua")"
grep -q 'output = "HDMI-A-1", mode = "2560x1440@60.0", position = "auto", scale = 1 ' "$tmp/eval" || fail "the scale applies at once" "$(cat "$tmp/eval")"
! grep -q 'eDP-1' "$lua" "$tmp/eval" || fail "the laptop's own panel is left alone"
pass "a large external screen does not inherit the laptop's scale"

# Seen once: the choice is the user's from then on.
sed -i 's/scale = 1 })/scale = 2 })/' "$lua"
run
[[ ! -e $tmp/eval && $(scale_given HDMI-A-1) == 2 ]] || fail "a screen is looked at once" "$(cat "$lua")"
sed -i '/HDMI-A-1/d' "$lua"
run
[[ ! -e $tmp/eval ]] || fail "a screen whose rule the user removed is not scaled again"
! grep -q 'HDMI-A-1' "$lua" || fail "a screen whose rule the user removed is not given one again"
pass "a screen is given a starting scale only the first time it is seen"

# Sizes and resolutions.
check() { # label width height millimetres expected
  rm -rf "$tmp/home/.local/state"
  default_file
  screens "$laptop" "$(screen DP-1 "$1" "$2" "$3" "$4" 3)"
  run
  [[ $(scale_given DP-1) == "$5" ]] || fail "$1 starts at $5" "$(scale_given DP-1) / $(cat "$lua")"
}
check "24 inch 1080p" 1920 1080 527 1
check "27 inch 4K" 3840 2160 597 1.6
check "32 inch 4K" 3840 2160 697 1.25
check "27 inch 5K" 5120 2880 597 2
pass "the starting scale follows pixels per inch"

# Left alone: a screen that already has the scale, one with its own rule, one
# that does not report its size.
rm -rf "$tmp/home/.local/state"
default_file
screens "$laptop" "$(screen DP-1 "Fits already" 2560 1440 600 1)" "$(screen DP-2 "No size" 1920 1080 0 1.6)" "$(screen DP-3 "Own rule" 2560 1440 600 1.6)"
echo 'hl.monitor({ output = "DP-3", mode = "preferred", position = "0x0", scale = 1.6 })' >>"$lua"
before=$(cat "$lua")
run
[[ ! -e $tmp/eval && $(cat "$lua") == "$before" ]] || fail "screens that fit, have a rule, or report no size are left alone" "$(cat "$lua")"
pass "screens that already fit, have their own rule, or report no size are left alone"

grep -q '^cuore-hyprland-monitor-scaling new-screens$' "$ROOT/bin/cuore-hyprland-monitor-watch" || fail "screens connected at login are looked at"
grep -q '^      cuore-hyprland-monitor-scaling new-screens$' "$ROOT/bin/cuore-hyprland-monitor-watch" || fail "a screen plugged in later is looked at"
pass "the monitor watcher looks at new screens"
