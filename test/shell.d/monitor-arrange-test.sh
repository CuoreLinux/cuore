#!/bin/bash
# Screens are placed next to each other without editing a file.
# cuore-hyprland-monitor-arrange moves them at once and writes every screen's
# place into monitors.lua; the arrange panel's layout maths keeps screens
# edge to edge.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home/.config/hypr"
lua="$tmp/home/.config/hypr/monitors.lua"

# The laptop's 1920x1080 at 1.6 (1200x675) with a 2560x1440 screen at 1.6
# (1600x900) to its right, as Hyprland places them by itself.
cat >"$tmp/bin/hyprctl" <<'SH'
#!/bin/bash
if [[ $1 == monitors ]]; then
  printf '[{"name":"eDP-1","description":"Laptop panel","focused":true,"disabled":false,"scale":1.6,"width":1920,"height":1080,"refreshRate":60.0,"x":0,"y":0,"transform":0},'
  printf '{"name":"HDMI-A-1","description":"Dell U2715H","focused":false,"disabled":false,"scale":1.6,"width":2560,"height":1440,"refreshRate":59.95,"x":1200,"y":0,"transform":0}]'
elif [[ $1 == eval ]]; then
  printf '%s\n' "$2" >"$FAKE_EVAL"
else
  exit 1
fi
SH
cat >"$tmp/bin/cuore-notification-send" <<'SH'
#!/bin/bash
printf '%s\n' "$*" >"$FAKE_NOTIFY"
SH
chmod +x "$tmp/bin/hyprctl" "$tmp/bin/cuore-notification-send"
run() {
  rm -f "$tmp/eval" "$tmp/notify"
  HOME="$tmp/home" FAKE_EVAL="$tmp/eval" FAKE_NOTIFY="$tmp/notify" PATH="$tmp/bin:$PATH" \
    "$ROOT/bin/cuore-hyprland-monitor-arrange" "$@" 2>"$tmp/stderr"
}
default_file() {
  cat >"$lua" <<'LUA'
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6

hl.env("GDK_SCALE", tostring(cuore_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })
LUA
}

# Listing: sizes are in layout pixels.
listed=$(run)
[[ $(jq -r '.[] | "\(.name) \(.width)x\(.height) \(.x),\(.y)"' <<<"$listed") == $'eDP-1 1200x675 0,0\nHDMI-A-1 1600x900 1200,0' ]] ||
  fail "screens are listed with their size in layout pixels" "$listed"
pass "the connected screens are listed"

# The Dell above, the laptop centred under it. Positions are given relative
# to each other and shifted to start at 0x0.
default_file
run HDMI-A-1=-200x-900 eDP-1=0x0
grep -q 'output = "HDMI-A-1", mode = "2560x1440@59.95", position = "0x0", scale = 1.6' "$tmp/eval" || fail "the moved screen moves at once" "$(cat "$tmp/eval")"
grep -q 'output = "eDP-1", mode = "1920x1080@60.0", position = "200x900", scale = 1.6' "$tmp/eval" || fail "the layout is shifted to start at 0x0" "$(cat "$tmp/eval")"
grep -qx 'hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "0x0", scale = 1.6 })' "$lua" || fail "the place is written for the moved screen" "$(cat "$lua")"
grep -qx 'hl.monitor({ output = "eDP-1", mode = "preferred", position = "200x900", scale = 1.6 })' "$lua" || fail "the place is written for every screen" "$(cat "$lua")"
grep -qx 'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })' "$lua" || fail "the rule for other screens stays"
pass "an arrangement applies at once and is written for every screen"

# A second arrangement rewrites the lines, also ones the user wrote with a
# computed place and the shared scale.
cat >"$lua" <<'LUA'
local cuore_gdk_scale = 2
local cuore_monitor_scale = 1.6
local laptop_x = 200
local dell_h = 900
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })
hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = cuore_monitor_scale })
hl.monitor({ output = "eDP-1", mode = "preferred", position = laptop_x .. "x" .. dell_h, scale = cuore_monitor_scale })
LUA
run HDMI-A-1=0x0 eDP-1=1600x225
grep -qx 'hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "0x0", scale = 1.6 })' "$lua" || fail "a rule keeps its mode and gets its scale as a number" "$(cat "$lua")"
grep -qx 'hl.monitor({ output = "eDP-1", mode = "preferred", position = "1600x225", scale = 1.6 })' "$lua" || fail "a computed place is replaced by the new one" "$(cat "$lua")"
[[ $(grep -c 'output = "eDP-1"' "$lua") == 1 ]] || fail "no second line is added for a screen that has one"
grep -qx 'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })' "$lua" || fail "the catch-all rule is not touched"
pass "an arrangement rewrites the lines a screen already has"

# A rule over several lines is reported, not half rewritten.
cat >"$lua" <<'LUA'
local cuore_monitor_scale = 1.6
hl.monitor({
  output = "HDMI-A-1",
  position = "0x0",
})
LUA
before=$(grep -v 'eDP-1' "$lua")
run HDMI-A-1=0x0 eDP-1=0x900
[[ $(grep -v 'eDP-1\|Scales picked\|^$' "$lua") == "$before" ]] || fail "a rule over several lines is left as it is" "$(cat "$lua")"
grep -qF 'Arrangement not saved' "$tmp/notify" || fail "an arrangement that cannot be written is reported"
grep -q 'output = "eDP-1".*position = "0x900"' "$tmp/eval" || fail "it still applies until the next login"
pass "a rule Cuore cannot rewrite is reported"

# Refusals: overlap, unknown screens, anything that is not NAME=XxY.
default_file
before=$(cat "$lua")
if run HDMI-A-1=600x0 eDP-1=0x0; then fail "overlapping screens are refused"; fi
grep -qF 'overlap' "$tmp/stderr" || fail "the refusal says why"
if run DP-9=0x0; then fail "an unknown screen is refused"; fi
for bad in 'eDP-1=0' 'eDP-1=axb' 'eDP-1=0x0;reboot' 'e"DP=0x0' 'eDP-1=0x0 })os.execute("x")'; do
  if run "$bad"; then fail "$bad is refused"; fi
done
[[ $(cat "$lua") == "$before" && ! -e $tmp/eval ]] || fail "a refused arrangement changes nothing"
run HDMI-A-1=1200x0
[[ ! -e $tmp/eval && $(cat "$lua") == "$before" ]] || fail "an arrangement that moves nothing changes nothing"
pass "overlaps, unknown screens and malformed places are refused"

# The arrange panel's layout maths.
run_node_test <<'JS'
const model = requireFromRoot('shell/plugins/panels/arrange/Model.js')
const laptop = { name: 'eDP-1', description: 'Laptop', x: 0, y: 0, width: 1200, height: 675 }
const dell = { name: 'HDMI-A-1', description: 'Dell Inc. DELL U2715H AB12CD3456EF', x: 1200, y: 0, width: 1600, height: 900 }
const two = [laptop, dell]

const listed = model.parseScreens(JSON.stringify([
  { name: 'eDP-1', description: 'Laptop', x: 0, y: 0, width: 1200, height: 675, focused: true },
  { name: 'bad name"', x: 0, y: 0, width: 10, height: 10 },
  { name: 'DP-1', x: 0, y: 0, width: 0, height: 10 },
]))
assertEqual(listed.length, 1, 'screens with an unsafe name or no size are left out')
assertDeepEqual(model.parseScreens('not json'), [], 'unreadable output lists nothing')
assertEqual(model.label(dell), 'Dell Inc. DELL U2715H', 'a tile is named without the serial number')
assertEqual(model.label({ name: 'DP-3', description: '' }), 'DP-3', 'a screen without a description is named by its connector')

// Dropped above the Dell, a little left of centre: it comes to rest centred on top.
assertDeepEqual(model.snap(two, 0, 1380, -700), { x: 1400, y: -675 }, 'a screen dropped above another rests on its top edge, centred when close')
// Dropped far to the lower right: against the right edge, in contact with it.
const right = model.snap(two, 0, 4000, 3000)
assertEqual(right.x, 2800, 'a screen dropped far away rests against the nearest edge')
assert(right.y <= 900 - 67 && right.y >= 0, 'and keeps contact with that edge')
// Dropped on top of the other screen: never overlapping.
const onTop = model.snap(two, 0, 1500, 100)
assert(!model.overlap({ x: onTop.x, y: onTop.y, width: 1200, height: 675 }, dell), 'a screen dropped on another does not overlap it')
// Aligned ends catch.
assertEqual(model.snap(two, 0, 2805, 20).y, 0, 'tops line up when close')
assertEqual(model.snap(two, 0, 2805, 210).y, 225, 'bottoms line up when close')
assertDeepEqual(model.snap([laptop], 0, 500, 500), { x: 0, y: 0 }, 'a single screen stays at 0,0')

// Three screens: the third never lands on either of the others.
const third = { name: 'DP-2', description: '', x: 2800, y: 0, width: 1920, height: 1080 }
const three = [laptop, dell, third]
for (const [x, y] of [[1300, 50], [0, 0], [2900, 100], [1900, -1200], [-3000, 400]]) {
  const spot = model.snap(three, 2, x, y)
  const tile = { x: spot.x, y: spot.y, width: 1920, height: 1080 }
  assert(!model.overlap(tile, laptop) && !model.overlap(tile, dell), `the third screen dropped at ${x},${y} overlaps none`)
}

const placed = model.place(two, 0, 1400, -675)
assertDeepEqual(placed.map(s => [s.name, s.x, s.y]), [['eDP-1', 200, 0], ['HDMI-A-1', 0, 675]], 'the layout is shifted to start at 0,0')
assert(model.changed(two, placed), 'a moved screen counts as a change')
assert(!model.changed(two, model.place(two, 0, 0, 0)), 'the same layout counts as no change')
assertDeepEqual(model.commandArguments(placed), ['eDP-1=200x0', 'HDMI-A-1=0x675'], 'the layout becomes the command arguments')

const fit = model.fit(two, 560, 320, 0.6)
assert(Math.abs(fit.scale - 0.12) < 0.0001, 'the layout is drawn to fill the given share of the map')
assert(Math.abs(fit.offsetX + 2800 * fit.scale / 2 - 280) < 0.001, 'and is centred in it')
JS
pass "the arrange map keeps screens edge to edge and never overlapping"

# The panel itself, loaded in a real Quickshell without being shown: a drop
# moves the tile through the layout maths and marks the layout as changed.
if ! command -v quickshell >/dev/null 2>&1; then
  pass "quickshell not installed; skipping the arrange panel runtime test"
  exit 0
fi

fixture=$(mktemp -d)
trap 'rm -rf "$tmp" "$fixture"' EXIT
ln -s "$ROOT/shell/Ui" "$fixture/Ui"
ln -s "$ROOT/shell/Commons" "$fixture/Commons"
ln -s "$ROOT/shell/plugins/panels/arrange" "$fixture/arrange"

cat >"$fixture/shell.qml" <<'QML'
import QtQuick
import Quickshell
import "arrange" as Arrange

ShellRoot {
  id: root

  function fail(message) {
    console.log("RESULT fail " + message)
    Qt.quit()
  }

  Arrange.Panel { id: panel }

  Timer {
    interval: 200
    running: true
    onTriggered: {
      if (panel.opened) return root.fail("the panel opens only when asked")
      var listed = [
        { name: "eDP-1", description: "Laptop", x: 0, y: 0, width: 1200, height: 675, focused: true },
        { name: "HDMI-A-1", description: "Dell", x: 1200, y: 0, width: 1600, height: 900, focused: false }
      ]
      panel.original = listed
      panel.screens = listed
      if (panel.dirty) return root.fail("an untouched layout is not a change")
      if (!(panel.view.scale > 0)) return root.fail("the map has a scale")

      // Pick up the laptop and drop it above the Dell.
      panel.dragIndex = 0
      panel.dragX = 1380
      panel.dragY = -700
      panel.drop()
      var laptop = panel.screens[0], dell = panel.screens[1]
      if (panel.dragIndex !== -1) return root.fail("a drop lets go of the tile")
      if (laptop.x !== 200 || laptop.y !== 0 || dell.x !== 0 || dell.y !== 675)
        return root.fail("the dropped tile rests above the other: " + JSON.stringify(panel.screens))
      if (!panel.dirty) return root.fail("a moved tile is a change")
      console.log("RESULT pass")
      Qt.quit()
    }
  }
}
QML

output=$(timeout 20 quickshell -p "$fixture" --no-color 2>&1) || {
  printf '%s\n' "$output" >&2
  fail "the arrange panel fixture exits cleanly"
}
if ! grep -q "RESULT pass" <<<"$output"; then
  printf '%s\n' "$output" >&2
  fail "the arrange panel loads and a drop moves the tile"
fi
if grep -E 'arrange/Panel\.qml.*(Error|is not|Cannot|Unable)' <<<"$output" >&2; then
  fail "the arrange panel loads without errors"
fi
pass "the arrange panel loads, and a drop moves the tile and marks the change"
