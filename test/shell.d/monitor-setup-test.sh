#!/bin/bash
# The scale and place of every screen are remembered for each set
# of connected screens, by the screen's description and not by its connector,
# and brought back when that set is connected again.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home"

# The fake compositor answers with the screens in $tmp/monitors and records
# what it is asked to run.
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

setup() {
  HOME="$tmp/home" FAKE_MONITORS="$tmp/monitors" FAKE_EVAL="$tmp/eval" \
    PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-hyprland-monitor-setup" "$@"
}

# screen NAME DESCRIPTION WIDTH HEIGHT SCALE X Y [DISABLED]
screen() {
  FOCUSED=${FOCUSED:-} jq -cn --arg name "$1" --arg description "$2" --argjson width "$3" --argjson height "$4" \
    --argjson scale "$5" --argjson x "$6" --argjson y "$7" --argjson disabled "${8:-false}" \
    '{name: $name, description: $description, width: $width, height: $height, refreshRate: 60.0,
      physicalWidth: 600, scale: $scale, x: $x, y: $y, transform: 0, disabled: $disabled,
      focused: ($name == env.FOCUSED)}'
}
screens() {
  jq -cs '.' >"$tmp/monitors"
  rm -f "$tmp/eval"
}

LAPTOP="Lenovo Group Limited 0x40A9"
WIDE="Dell Inc. DELL P3424WE 7XY2Z90"
TALL="Dell Inc. DELL U2715H AB12CD3456EF"

# The wide screen at 1.25 to the right of the laptop, as the user arranged it.
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 0 555
  screen DP-1 "$WIDE" 3440 1440 1.25 1200 0
} | screens
setup save

# It comes back on another connector, at scale 1 and placed by the compositor.
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 0 0
  screen DP-2 "$WIDE" 3440 1440 1 1200 0
} | screens
setup apply
grep -qF 'output = "DP-2", mode = "3440x1440@60.0", position = "1200x0", scale = 1.25' "$tmp/eval" ||
  fail "the screen gets its scale back under another connector name" "$(cat "$tmp/eval" 2>/dev/null)"
grep -qF 'output = "eDP-1", mode = "1920x1080@60.0", position = "0x555", scale = 1.6' "$tmp/eval" ||
  fail "the laptop's screen gets its place back" "$(cat "$tmp/eval")"
setup knows DP-2 || fail "the set knows the screen under its new connector name"
pass "a screen's scale and place follow the screen, not the connector"

# The other screen is another set: above the laptop, with its own scale. The
# laptop's place there is its own and does not disturb the first set.
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 0 555
  screen HDMI-A-1 "$TALL" 2560 1440 1.6 1200 0
} | screens
status=0
setup apply || status=$?
[[ $status == 1 && ! -e $tmp/eval ]] || fail "a set never arranged is left to the compositor" "$status"
setup knows HDMI-A-1 && fail "a set never arranged knows no screen"
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 200 1152
  screen HDMI-A-1 "$TALL" 2560 1440 1.25 0 0
} | screens
setup save
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 200 1152
  screen DP-1 "$WIDE" 3440 1440 1 1200 0
} | screens
setup apply
grep -qF 'output = "eDP-1", mode = "1920x1080@60.0", position = "0x555"' "$tmp/eval" ||
  fail "the first set still has the laptop where it was put for it" "$(cat "$tmp/eval")"
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 0 555
  screen HDMI-A-1 "$TALL" 2560 1440 1.6 1200 0
} | screens
setup apply
grep -qF 'output = "HDMI-A-1", mode = "2560x1440@60.0", position = "0x0", scale = 1.25' "$tmp/eval" ||
  fail "the second set has its own scale" "$(cat "$tmp/eval")"
grep -qF 'output = "eDP-1", mode = "1920x1080@60.0", position = "200x1152"' "$tmp/eval" ||
  fail "the second set has its own place for the laptop" "$(cat "$tmp/eval")"
pass "each set of screens keeps its own arrangement"

# Nothing to change: nothing is run.
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 200 1152
  screen HDMI-A-1 "$TALL" 2560 1440 1.25 0 0
} | screens
setup apply
[[ ! -e $tmp/eval ]] || fail "an arrangement already in place is not set again" "$(cat "$tmp/eval")"
pass "an arrangement already in place is left alone"

# Lid shut: the laptop's screen is off. It is not turned on, and saving the
# set again keeps what was remembered for it.
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 0 0 true
  screen HDMI-A-1 "$TALL" 2560 1440 1.6 0 0
} | screens
setup apply
grep -q 'eDP-1' "$tmp/eval" && fail "a screen that is off is not turned on" "$(cat "$tmp/eval")"
grep -qF 'output = "HDMI-A-1"' "$tmp/eval" || fail "the screen that is on is still arranged with the lid shut"
setup save
setup show | grep -qF "$LAPTOP"$'\t'"1.6"$'\t'"200"$'\t'"1152" ||
  fail "the screen that is off keeps what was remembered for it" "$(setup show)"
pass "a screen that is off stays off and keeps its place"

# What a file says is data: a line that does not read as scale and place is
# not used, and a description is never run.
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 0 0
  screen DP-3 'Evil" }) os.execute("touch '"$tmp"'/pwned") --' 1920 1080 1 1200 0
} | screens
setup save
file=$(find "$tmp/home/.config/cuore/screens" -name '*.tsv' -newer "$tmp/monitors")
sed -i "s|^$LAPTOP\t.*|$LAPTOP\t1.6 }) os.execute(\"touch $tmp/pwned\") --\t0\t0|" "$file"
{
  screen eDP-1 "$LAPTOP" 1920 1080 2 50 50
  screen DP-3 'Evil" }) os.execute("touch '"$tmp"'/pwned") --' 1920 1080 2 1200 0
} | screens
setup apply
grep -q 'eDP-1' "$tmp/eval" && fail "a line that is not scale and place is not used" "$(cat "$tmp/eval")"
grep -q 'execute' "$tmp/eval" && fail "nothing from a description or a file reaches the compositor as code" "$(cat "$tmp/eval")"
grep -qF 'output = "DP-3", mode = "1920x1080@60.0", position = "1200x0", scale = 1' "$tmp/eval" ||
  fail "a screen with an odd description is still arranged by its connector" "$(cat "$tmp/eval")"
pass "a remembered arrangement is only ever data"

# Two screens of one model without a serial are told apart by their connector.
{
  screen DP-1 "Acme Twin" 1920 1080 1 0 0
  screen DP-2 "Acme Twin" 1920 1080 1.25 1920 0
} | screens
setup save
{
  screen DP-1 "Acme Twin" 1920 1080 1 0 0
  screen DP-2 "Acme Twin" 1920 1080 1 1920 0
} | screens
setup apply
grep -qF 'output = "DP-2", mode = "1920x1080@60.0", position = "1920x0", scale = 1.25' "$tmp/eval" ||
  fail "twins keep their own scale" "$(cat "$tmp/eval")"
grep -q 'output = "DP-1"' "$tmp/eval" && fail "the twin that is right is left alone" "$(cat "$tmp/eval")"
pass "two screens of the same model are told apart"

setup forget
status=0
setup apply || status=$?
[[ $status == 1 ]] || fail "a forgotten set is left to the compositor again" "$status"
status=0
setup nonsense >/dev/null 2>&1 || status=$?
[[ $status == 2 ]] || fail "an unknown argument is a usage error" "$status"
pass "a set can be forgotten"

# The pickers remember what they set: the scale picker, Arrange, and the
# first look at a new screen leaves a remembered screen alone.
cat >"$tmp/bin/cuore-notification-send" <<'SH'
#!/bin/bash
exit 0
SH
chmod +x "$tmp/bin/cuore-notification-send"
tool() {
  local name=$1
  shift
  HOME="$tmp/home" XDG_STATE_HOME="$tmp/home/.local/state" FAKE_MONITORS="$tmp/monitors" FAKE_EVAL="$tmp/eval" \
    PATH="$tmp/bin:$ROOT/bin:$PATH" "$ROOT/bin/$name" "$@" >/dev/null 2>&1
}
mkdir -p "$tmp/home/.config/hypr"
rm -rf "$tmp/home/.config/cuore/screens"
export FOCUSED=DP-1
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 0 555
  screen DP-1 "$WIDE" 3440 1440 1.25 1200 0
} | screens
tool cuore-hyprland-monitor-scaling 1.25
setup show | grep -qF "$WIDE"$'\t'"1.25"$'\t'"1200"$'\t'"0" || fail "a picked scale is remembered for the set" "$(setup show)"
rm -rf "$tmp/home/.config/cuore/screens"
tool cuore-hyprland-monitor-arrange eDP-1=0x600
setup show | grep -qF "$LAPTOP" || fail "an arrangement is remembered for the set" "$(setup show)"

# The wide screen returns as DP-2, never seen under that name: without the
# remembered set it would be given a scale from its size again.
: >"$tmp/home/.config/hypr/monitors.lua"
{
  screen eDP-1 "$LAPTOP" 1920 1080 1.6 0 555
  screen DP-2 "$WIDE" 3440 1440 2 1200 0
} | screens
tool cuore-hyprland-monitor-scaling new-screens
[[ ! -e $tmp/eval ]] || fail "a remembered screen on a new connector is not given a first scale again" "$(cat "$tmp/eval")"
grep -q 'DP-2' "$tmp/home/.config/hypr/monitors.lua" && fail "no rule is written for a remembered screen"
setup forget
rm -f "$tmp/home/.local/state/cuore/monitors-seen"
tool cuore-hyprland-monitor-scaling new-screens
grep -qF 'output = "DP-2"' "$tmp/eval" || fail "the same screen without a remembered set does get a first scale" "$(cat "$tmp/eval" 2>/dev/null)"
pass "the scale picker and Arrange remember, and a remembered screen is not treated as new"

# The watcher brings the arrangement back at its start, when a screen comes or
# goes, and after a reload.
watch="$ROOT/bin/cuore-hyprland-monitor-watch"
[[ $(grep -c '^ *restore_setup$' "$watch") == 4 ]] || fail "the watcher restores at start, on added, removed and reloaded" "$(grep -n restore_setup "$watch")"
for event in monitoradded monitorremoved configreloaded; do
  awk -v event="$event" '$0 ~ event { inside = 1 } inside && /restore_setup/ { found = 1 } inside && /;;/ { exit } END { exit !found }' "$watch" ||
    fail "the watcher restores the arrangement on $event"
done
pass "the watcher restores the arrangement on every screen change"
