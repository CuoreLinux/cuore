#!/bin/bash
# Quick Settings (D186): one bar panel with the everyday switches. Checks the
# rows the model builds, the status command behind the switches the shell
# cannot read itself, the default bar layout, and the migration that adds the
# widget to a bar the user has changed.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

run_node_test <<'JS'
const fs = require('fs')
const model = requireFromRoot('shell/plugins/panels/quick-settings/Model.js')
const panel = fs.readFileSync(root + '/shell/plugins/panels/quick-settings/Panel.qml', 'utf8')
const layout = JSON.parse(fs.readFileSync(root + '/config/cuore/shell.json', 'utf8')).bar.layout
const indicators = fs.readFileSync(root + '/shell/plugins/bar/widgets/Indicators.qml', 'utf8')

assertDeepEqual(
  model.SWITCHES.map(function(item) { return item.label }),
  ['Night Light', 'Do Not Disturb', 'Stay Awake', 'Touchpad', 'Natural Scrolling', 'Workspace Swipe', 'Window Gaps', 'Battery Percentage'],
  'quick settings has the eight switches in order'
)

assertDeepEqual(
  model.parseStatus('touchpad\ton\nnatural-scroll\toff\nwindow-gaps\tabsent\nbroken line\nx\tmaybe\n'),
  { touchpad: 'on', 'natural-scroll': 'off', 'window-gaps': 'absent' },
  'quick settings reads on, off and absent and nothing else'
)

const laptop = model.parseStatus('touchpad\ton\nnatural-scroll\ton\nworkspace-swipe\toff\nwindow-gaps\ton\nbattery-percentage\toff\n')
const rows = model.rows(laptop, { 'night-light': true, 'stay-awake': false }, {})
assertDeepEqual(rows.map(function(row) { return row.id + '=' + row.checked }), [
  'night-light=true', 'do-not-disturb=false', 'stay-awake=false', 'touchpad=true', 'natural-scroll=true',
  'workspace-swipe=false', 'window-gaps=true', 'battery-percentage=false'
], 'quick settings shows every switch with its state on a laptop')

const desktop = model.parseStatus('touchpad\tabsent\nnatural-scroll\tabsent\nworkspace-swipe\tabsent\nwindow-gaps\toff\nbattery-percentage\tabsent\n')
assertDeepEqual(model.rows(desktop, {}, {}).map(function(row) { return row.id }),
  ['night-light', 'do-not-disturb', 'stay-awake', 'window-gaps'],
  'quick settings leaves out the laptop switches on a desktop')
assertDeepEqual(model.rows({}, {}, {}).map(function(row) { return row.id }),
  ['night-light', 'do-not-disturb', 'stay-awake'],
  'quick settings shows only the service switches before the status arrives')

assertEqual(model.rows(laptop, {}, { 'workspace-swipe': true })[5].checked, true, 'a click shows at once, before the next status')
assertDeepEqual(model.rows(laptop, {}, {})[4].command, ['cuore-hyprland-toggle', 'ordinary-scroll'], 'natural scrolling flips the ordinary-scroll toggle')
assertEqual(model.clampIndex(9, 4), 3, 'the keyboard cursor stops at the last row')

assert(/setNightlight\(!checked\)/.test(panel), 'night light goes through its service')
assert(/setDoNotDisturb\(!checked\)/.test(panel), 'do not disturb goes through its service')
assert(/setIdleEnabled\(checked\)/.test(panel), 'stay awake goes through the idle service')
assert(/command: \["cuore-quick-settings-status"\]/.test(panel), 'the panel asks the status command')

assertDeepEqual(layout.right[layout.right.length - 1], { id: 'cuore.quick-settings' }, 'quick settings is the last widget on the right')
assert(/defaultIndicatorEntries: \[ "Dictation", "ScreenRecording", "Reminder", "NightLight", "Dnd", "StayAwake" \]/.test(indicators),
  'the three switches keep their mark in the bar')
const indicator = fs.readFileSync(root + '/shell/Ui/BarIndicator.qml', 'utf8')
assert(/indicatorBlock === "inactive" \? !effectiveActive && !activeOnly : true/.test(indicator),
  'an active-only indicator is not offered on hover')
for (const name of ['NightLight', 'Dnd', 'StayAwake']) {
  const source = fs.readFileSync(root + '/shell/plugins/bar/indicators/' + name + '.qml', 'utf8')
  assert(/activeOnly: !\(settings && settings\.activeOnly === false\)/.test(source), name + ' shows only while it is on')
}
for (const name of ['Dictation', 'ScreenRecording', 'Reminder']) {
  const source = fs.readFileSync(root + '/shell/plugins/bar/indicators/' + name + '.qml', 'utf8')
  assert(!/activeOnly/.test(source), name + ' is still offered on hover')
}
JS

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home/.local/state/cuore/toggles/hypr" "$tmp/home/.config/cuore"
toggles="$tmp/home/.local/state/cuore/toggles/hypr"
cat >"$tmp/bin/cuore-hw-touchpad" <<'SH'
#!/bin/bash
[[ -e $FAKES/touchpad ]] && echo "Fake Touchpad"
SH
cat >"$tmp/bin/cuore-hw-laptop" <<'SH'
#!/bin/bash
[[ -e $FAKES/laptop ]]
SH
chmod +x "$tmp/bin/cuore-hw-touchpad" "$tmp/bin/cuore-hw-laptop"
status() { FAKES="$tmp" HOME="$tmp/home" XDG_CONFIG_HOME="$tmp/home/.config" PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-quick-settings-status"; }

expected=$'touchpad\tabsent\nnatural-scroll\tabsent\nworkspace-swipe\tabsent\nwindow-gaps\ton\nbattery-percentage\tabsent'
[[ $(status) == "$expected" ]] || fail "a desktop has only the window gaps switch" "$(status)"

touch "$tmp/touchpad" "$tmp/laptop"
expected=$'touchpad\ton\nnatural-scroll\ton\nworkspace-swipe\toff\nwindow-gaps\ton\nbattery-percentage\toff'
[[ $(status) == "$expected" ]] || fail "a fresh laptop scrolls naturally with the touchpad on" "$(status)"

touch "$toggles/touchpad-disabled-name" "$toggles/ordinary-scroll.lua" "$toggles/workspace-swipe.lua" "$toggles/window-no-gaps.lua"
printf '{"bar":{"layout":{"right":[{"id":"cuore.power","showPercentage":true}]}}}\n' >"$tmp/home/.config/cuore/shell.json"
expected=$'touchpad\toff\nnatural-scroll\toff\nworkspace-swipe\ton\nwindow-gaps\toff\nbattery-percentage\ton'
[[ $(status) == "$expected" ]] || fail "every switch follows its file" "$(status)"

# The migration adds the widget to a changed bar once, and leaves the rest.
migration=$(grep -l "Add Quick Settings to the bar" "$ROOT"/migrations/*.sh)
config="$tmp/home/.config/cuore/shell.json"
migrate() { HOME="$tmp/home" bash -euo pipefail "$migration" >/dev/null; }
migrate
migrate
[[ $(jq -c '.bar.layout.right' "$config") == '[{"id":"cuore.power","showPercentage":true},{"id":"cuore.quick-settings"}]' ]] ||
  fail "the migration appends quick settings once" "$(cat "$config")"
rm "$config"
migrate
[[ ! -e $config ]] || fail "the migration leaves an unchanged bar alone"

pass "quick settings shows the everyday switches and follows their state"
