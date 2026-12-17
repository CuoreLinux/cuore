#!/bin/bash
# A screen with its own hl.monitor line in monitors.lua. The picker
# must set that screen's scale where the rule is, keep its neighbours edge to
# edge, and say so when the rule is one it cannot rewrite.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

stub_bin="$test_tmp/bin"
eval_out="$test_tmp/hyprctl-eval"
notify_out="$test_tmp/notify"
home_dir="$test_tmp/home"
monitor_lua="$home_dir/.config/hypr/monitors.lua"
mkdir -p "$stub_bin" "$home_dir/.config/hypr"

# An external 2560x1440 screen at the top left with the laptop's 1920x1080
# below it, both at 1.6: 1600x900 and 1200x675 logical pixels.
cat >"$stub_bin/hyprctl" <<'SH'
#!/bin/bash
if [[ $1 == "monitors" && $2 == "-j" ]]; then
  focused=${CUORE_TEST_FOCUSED:-HDMI-A-1}
  printf '[{"name":"eDP-1","focused":%s,"scale":1.6,"width":1920,"height":1080,"refreshRate":60.0,"x":200,"y":900,"transform":0},' \
    "$([[ $focused == eDP-1 ]] && echo true || echo false)"
  printf '{"name":"HDMI-A-1","focused":%s,"scale":1.6,"width":2560,"height":1440,"refreshRate":60.0,"x":0,"y":0,"transform":0},' \
    "$([[ $focused == HDMI-A-1 ]] && echo true || echo false)"
  printf '{"name":"DP-2","focused":false,"scale":1,"width":1920,"height":1080,"refreshRate":60.0,"x":1600,"y":0,"transform":0}]'
elif [[ $1 == "eval" ]]; then
  printf '%s\n' "$2" >"$CUORE_TEST_HYPRCTL_EVAL_OUT"
else
  exit 1
fi
SH
cat >"$stub_bin/cuore-notification-send" <<'SH'
#!/bin/bash
printf '%s\n' "$*" >"$CUORE_TEST_NOTIFY_OUT"
SH
chmod +x "$stub_bin/hyprctl" "$stub_bin/cuore-notification-send"

run_scaling() {
  rm -f "$eval_out" "$notify_out"
  HOME="$home_dir" XDG_STATE_HOME="$home_dir/.local/state" PATH="$stub_bin:$PATH" \
    CUORE_TEST_HYPRCTL_EVAL_OUT="$eval_out" CUORE_TEST_NOTIFY_OUT="$notify_out" \
    "$ROOT/bin/cuore-hyprland-monitor-scaling" "$@" 2>"$test_tmp/stderr"
}

written_out() {
  cat >"$monitor_lua" <<'LUA'
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6
hl.env("GDK_SCALE", tostring(cuore_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })
hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = 1.6 })
hl.monitor({ output = "eDP-1", mode = "preferred", position = "200x900", scale = 1.6 })
hl.monitor({ output = "DP-2", mode = "preferred", position = "1600x0", scale = 1 })
LUA
}

# The external screen goes from 1.6 to 1.25: 2048x1152 logical pixels.
written_out
CUORE_TEST_FOCUSED=HDMI-A-1 run_scaling 1.25
grep -Fx 'hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = 1.25 })' "$monitor_lua" >/dev/null ||
  fail "the screen's own rule takes the new scale" "$(cat "$monitor_lua")"
grep -Fx 'local cuore_monitor_scale = 1.6' "$monitor_lua" >/dev/null ||
  fail "the catch-all's scale is left alone when the screen has its own rule"
pass "the picker writes the scale into the screen's own rule"

grep -Fx 'hl.monitor({ output = "eDP-1", mode = "preferred", position = "200x1152", scale = 1.6 })' "$monitor_lua" >/dev/null ||
  fail "the screen below moves down to stay edge to edge" "$(cat "$monitor_lua")"
grep -Fx 'hl.monitor({ output = "DP-2", mode = "preferred", position = "2048x0", scale = 1 })' "$monitor_lua" >/dev/null ||
  fail "the screen to the right moves right to stay edge to edge" "$(cat "$monitor_lua")"
pass "neighbours stay edge to edge in monitors.lua"

applied=$(cat "$eval_out")
[[ $applied == *'output = "HDMI-A-1", mode = "2560x1440@60.0", position = "0x0", scale = 1.25'* ]] ||
  fail "the scale is applied at once, where the screen stands" "$applied"
[[ $applied == *'output = "eDP-1", mode = "1920x1080@60.0", position = "200x1152", scale = 1.6'* &&
  $applied == *'output = "DP-2", mode = "1920x1080@60.0", position = "2048x0", scale = 1 '* ]] ||
  fail "the neighbours are moved at once" "$applied"
[[ $applied != *'"auto"'* ]] || fail "a hand-arranged screen is not sent to an automatic position" "$applied"
pass "the change is applied at once without breaking the arrangement"

# The laptop screen has nothing to its right or below: only its rule changes.
written_out
CUORE_TEST_FOCUSED=eDP-1 run_scaling 1.25
grep -Fx 'hl.monitor({ output = "eDP-1", mode = "preferred", position = "200x900", scale = 1.25 })' "$monitor_lua" >/dev/null ||
  fail "the laptop screen's own rule takes the new scale" "$(cat "$monitor_lua")"
grep -Fx 'hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = 1.6 })' "$monitor_lua" >/dev/null ||
  fail "a screen above is left alone"
grep -Fx 'local cuore_gdk_scale = 1' "$monitor_lua" >/dev/null || fail "the GDK scale follows"
pass "a screen with no neighbour after it changes alone"

# A rule that follows the picker's variable keeps working the old way.
cat >"$monitor_lua" <<'LUA'
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })
hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = cuore_monitor_scale })
LUA
CUORE_TEST_FOCUSED=HDMI-A-1 run_scaling 1.25
grep -Fx 'local cuore_monitor_scale = 1.25' "$monitor_lua" >/dev/null || fail "a rule on the variable changes the variable"
grep -Fx 'hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = cuore_monitor_scale })' "$monitor_lua" >/dev/null ||
  fail "a rule on the variable is not rewritten"
pass "a rule that follows the picker's variable still does"

# A rule the picker cannot rewrite: applied for now, and the user is told.
cat >"$monitor_lua" <<'LUA'
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6
local big = 1.6
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })
hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = big })
LUA
before=$(cat "$monitor_lua")
CUORE_TEST_FOCUSED=HDMI-A-1 run_scaling 1.25
[[ $(cat "$monitor_lua") == "$before" ]] || fail "a rule the picker cannot read is left untouched"
grep -F 'scale = 1.25' "$eval_out" >/dev/null || fail "the scale is still applied for now"
grep -F 'Scale not saved' "$notify_out" >/dev/null || fail "the user is told the scale was not saved"
grep -F 'HDMI-A-1' "$test_tmp/stderr" >/dev/null || fail "the reason names the screen"
pass "a rule the picker cannot rewrite is said, not ignored"

cat >"$monitor_lua" <<'LUA'
local cuore_monitor_scale = 1.6
hl.monitor({
  output = "HDMI-A-1",
  scale = 1.6,
})
LUA
before=$(cat "$monitor_lua")
CUORE_TEST_FOCUSED=HDMI-A-1 run_scaling 1.25
[[ $(cat "$monitor_lua") == "$before" ]] || fail "a rule over several lines is left untouched"
grep -F 'Scale not saved' "$notify_out" >/dev/null || fail "a rule over several lines is reported"
pass "a rule spread over several lines is reported too"

# A commented-out rule is no rule.
cat >"$monitor_lua" <<'LUA'
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6
-- hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = 2 })
LUA
CUORE_TEST_FOCUSED=HDMI-A-1 run_scaling 1.25
grep -Fx -- '-- hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = 2 })' "$monitor_lua" >/dev/null ||
  fail "a commented rule is left as it is" "$(cat "$monitor_lua")"
[[ $(tail -n 1 "$monitor_lua") == 'hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1.25 })' ]] ||
  fail "a commented rule does not count: the screen gets a rule of its own" "$(cat "$monitor_lua")"
pass "a commented-out rule does not count"

# With several screens connected and no rule of its own, the pick is
# for the focused screen alone and is remembered in a rule for that screen.
default_file() {
  cat >"$monitor_lua" <<'LUA'
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6

hl.env("GDK_SCALE", tostring(cuore_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })
LUA
}

default_file
CUORE_TEST_FOCUSED=HDMI-A-1 run_scaling 1.25
grep -qx 'local cuore_monitor_scale = 1.6' "$monitor_lua" || fail "the other screens keep the shared scale" "$(cat "$monitor_lua")"
[[ $(tail -n 1 "$monitor_lua") == 'hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1.25 })' ]] ||
  fail "the focused screen gets a rule of its own" "$(tail -n 2 "$monitor_lua")"
grep -q 'output = "HDMI-A-1".*scale = 1.25' "$eval_out" || fail "the focused screen changes at once" "$(cat "$eval_out")"
! grep -q 'eDP-1' "$eval_out" || fail "only the focused screen is changed" "$(cat "$eval_out")"
pass "with several screens a pick is for the focused screen alone"

CUORE_TEST_FOCUSED=HDMI-A-1 run_scaling 2
[[ $(grep -c 'output = "HDMI-A-1"' "$monitor_lua") == 1 ]] || fail "a second pick rewrites the screen's rule" "$(cat "$monitor_lua")"
grep -qx 'hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 2 })' "$monitor_lua" ||
  fail "a second pick sets the new scale in the screen's rule" "$(cat "$monitor_lua")"
CUORE_TEST_FOCUSED=eDP-1 run_scaling 1.25
grep -qx 'hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.25 })' "$monitor_lua" ||
  fail "each screen gets its own rule" "$(cat "$monitor_lua")"
grep -qx 'hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 2 })' "$monitor_lua" ||
  fail "one screen's pick leaves the other's rule alone" "$(cat "$monitor_lua")"
[[ $(grep -c 'Scales picked per screen' "$monitor_lua") == 1 ]] || fail "the added rules have one heading"
pass "each screen keeps its own scale, in its own rule"
