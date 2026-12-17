#!/bin/bash
# The workspace overview (D111): its logic, and that the gestures and Super + Tab
# reach it.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

plugin="$ROOT/shell/plugins/overview"
input="$ROOT/default/hypr/input.lua"

[[ $(jq -r .id "$plugin/manifest.json") == cuore.overview ]] || fail "the overview is the built-in plugin cuore.overview"
[[ $(jq -r '.kinds[0]' "$plugin/manifest.json") == service ]] || fail "the overview is a service, loaded at startup"
pass "the overview is a built-in service"

for name in toggle close; do
  grep -qF "hl.dsp.global(\"cuore.overview:$name\")" "$input" || fail "a gesture dispatches cuore.overview:$name"
  grep -A1 -F 'appid: "cuore.overview"' "$plugin/Overview.qml" | grep -qF "name: \"$name\"" ||
    fail "the overview listens for cuore.overview:$name"
done
grep -qE 'fingers = 3, direction = "up", action = function\(\) hl.dispatch\(hl.dsp.global\("cuore.overview:toggle"\)\)' "$input" ||
  fail "three fingers up opens the overview"
grep -qE 'fingers = 3, direction = "down", action = function\(\) hl.dispatch\(hl.dsp.global\("cuore.overview:close"\)\)' "$input" ||
  fail "three fingers down closes the overview"
pass "three fingers up opens the overview and down closes it"

# Load the tiling bindings with a stub hl that records each one, global
# dispatches as "global:<name>" and anything else as "other".
bindings=$(
  CUORE_PATH="$ROOT" lua <<'LUA'
package.path = os.getenv("CUORE_PATH") .. "/?.lua;" .. package.path
local function other() return "other" end
local function global(name)
  return setmetatable({}, { __tostring = function() return "global:" .. name end })
end
local dsp = setmetatable({ global = global }, {
  __index = function() return setmetatable({}, { __index = function() return other end, __call = other }) end,
})
hl = { dsp = dsp, bind = function(keys, dispatcher, opts)
  opts = opts or {}
  local flags = {}
  for _, flag in ipairs({ "release", "transparent", "non_consuming", "ignore_mods" }) do
    if opts[flag] then table.insert(flags, flag) end
  end
  print(table.concat({ keys, tostring(dispatcher), table.concat(flags, ","), opts.description or "" }, "\t"))
end }
require("default.hypr.helpers")
require("default.hypr.bindings.tiling")
LUA
)
[[ -n $bindings ]] || fail "the tiling bindings load"

grep -qP '^SUPER \+ TAB\tglobal:cuore.overview:next\t\t\S' <<<"$bindings" ||
  fail "Super + Tab opens the overview or selects the next workspace" "$(grep -F 'TAB' <<<"$bindings")"
grep -qP '^SUPER \+ SHIFT \+ TAB\tglobal:cuore.overview:previous\t\t\S' <<<"$bindings" ||
  fail "Super + Shift + Tab selects the previous workspace"
grep -qP '^SUPER \+ CTRL \+ TAB\tother\t\tFormer workspace$' <<<"$bindings" || fail "Super + Ctrl + Tab still goes to the former workspace"
grep -qP '^SUPER \+ ALT \+ TAB\tother\t\tNext window in group$' <<<"$bindings" || fail "Super + Alt + Tab still cycles the group"
for key in Super_L Super_R; do
  # Hyprland 0.56 (KeybindManager.cpp) shadows a non-transparent binding whose
  # key is held when another binding fires, so without "transparent" letting go
  # of Super after Super + Tab would never reach the overview.
  # Not a release binding: Hyprland 0.57 doesn't run one when Super
  # goes up while Tab is still down, as a fast Super + Tab does. A held global
  # shortcut is told about its key going up whatever else is held.
  grep -qP "^SUPER \+ $key\tglobal:cuore.overview:commit\ttransparent,non_consuming,ignore_mods\t\$" <<<"$bindings" ||
    fail "letting go of $key goes to the selected workspace: held, not a release binding; unshadowed, unconsumed and with Shift held" \
      "$(grep -F "$key" <<<"$bindings")"
done
(($(grep -c -P '^SUPER( \+ SHIFT)? \+ TAB\t' <<<"$bindings") == 2)) ||
  fail "Super + Tab and Super + Shift + Tab have no other binding (they used to jump straight to the next workspace)"
for name in next previous commit; do
  grep -A1 -F 'appid: "cuore.overview"' "$plugin/Overview.qml" | grep -qF "name: \"$name\"" ||
    fail "the overview listens for cuore.overview:$name"
done
# Super going up arrives as the shortcut's release; Super going down, its
# press, must do nothing.
commit_block=$(grep -A6 -F 'name: "commit"' "$plugin/Overview.qml")
grep -qF 'onReleased: root.commit()' <<<"$commit_block" ||
  fail "the overview goes to the selected workspace when the commit shortcut is released"
! grep -qF 'onPressed' <<<"$commit_block" || fail "pressing Super does nothing in the overview"
pass "holding Super, Tab cycles through the overview and letting go switches"

# The highlight (D116): the pointer highlights a card only while over it, and
# only after it has moved; the workspace you are on carries a "Current" tag.
qml=$plugin/Overview.qml
! grep -qF 'onEntered: root.selectedIndex' "$qml" || fail "hovering a card doesn't leave it selected"
grep -qF 'onHoveredChanged: if (!hovered) root.pointerLeft(card.index)' "$qml" || fail "leaving a card hands the highlight back"
grep -qF 'Logic.commitTarget(opened, workspaces, highlighted)' "$qml" || fail "letting go of Super goes to the highlighted card"
grep -qF 'root.workspaces[root.highlighted]' "$qml" || fail "Return goes to the highlighted card"
grep -qF 'opacity: selected ? 1 : 0.7' "$qml" || fail "the other cards dim slightly"
grep -A1 -F 'id: currentTag' "$qml" | grep -qF 'visible: card.modelData.focused' || fail "the current workspace is tagged"
grep -qF 'text: "Current"' "$qml" || fail "the tag says Current"
grep -A3 -F 'id: currentTag' "$qml" | grep -qF 'anchors { left: label.right;' || fail "the tag follows the workspace's own name"
pass "the highlight follows the pointer only while it is over a card, and the current workspace is tagged"

# Order of visit (D117): a quick Super + Tab flips to the previous workspace.
grep -qF 'pendingSteps = step' "$qml" || fail "the first Tab already selects the previous workspace"
grep -qF 'commitPending = true' "$qml" || fail "letting go of Super before the overview has drawn still switches"
grep -qF 'list = Logic.sortByRecent(list, recent)' "$qml" || fail "the cards are in order of visit"
grep -qF 'function onFocusedWorkspaceChanged() { visitTimer.restart() }' "$qml" || fail "visits are noted when focus settles"
pass "a quick Super + Tab flips to the previous workspace, and the cards are in order of visit"

run_node_test <<'JS'
const logic = requireFromRoot('shell/plugins/overview/OverviewLogic.js')

assertEqual(logic.normalizeAddress('55aa'), '0x55aa', 'addresses gain their 0x')
assertEqual(logic.normalizeAddress('0xZZ'), '', 'a malformed address is dropped')

const names = logic.appNameIndex([
  { name: 'Files', startupClass: 'org.gnome.Nautilus', id: 'org.gnome.Nautilus' },
  { name: 'Claude', id: 'claude', execString: 'cuore-launch-webapp https://claude.ai/' },
  { name: '' }
])
assertEqual(logic.appName('org.gnome.Nautilus', names), 'Files', 'apps are named from their launcher')
assertEqual(logic.appName('chrome-claude.ai__-Default', names), 'Claude', 'web apps are named from their launcher')
assertEqual(logic.appName('chrome-www.example.com__-Default', names), 'Example', 'unknown web apps are named after their site')
assertEqual(logic.appName('soffice', names), 'LibreOffice', 'LibreOffice is named')
assertEqual(logic.appName('com.example.notes', names), 'Notes', 'unknown apps are named from their class')

assertEqual(logic.windowLabel('foot', 'alex@laptop:~/code', 'Foot'), '~/code', 'a terminal shows its directory')
assertEqual(logic.windowLabel('kitty', 'nvim notes.md', 'Kitty'), 'nvim notes.md', 'a terminal shows what it runs')
assertEqual(logic.windowLabel('foot', 'foot', 'Foot'), 'Foot', 'an untitled terminal shows its name')
assertEqual(logic.windowLabel('firefox', 'A page', 'Firefox'), 'Firefox', 'other apps keep their name')

const state = {
  monitors: [{ id: 0, x: 0, y: 0, width: 2880, height: 1800, scale: 1.5, focused: true, activeWorkspace: { id: 2 } }],
  workspaces: [
    { id: 1, name: '1', monitorID: 0, windows: 1 },
    { id: 2, name: '2', monitorID: 0, windows: 0 },
    { id: 3, name: '3', monitorID: 0, windows: 0 },
    { id: -98, name: 'special', monitorID: 0, windows: 1 }
  ],
  clients: [
    { address: '0xb', workspace: { id: 1 }, class: 'foot', title: 'alex@laptop:~', at: [960, 0], size: [960, 1200], floating: true },
    { address: '0xa', workspace: { id: 1 }, class: 'org.gnome.Nautilus', title: 'Home', at: [0, 0], size: [960, 1200] },
    { address: '0xc', workspace: { id: 1 }, class: 'foot', hidden: true, at: [0, 0], size: [1, 1] },
    { address: '0xd', workspace: { id: -98 }, class: 'foot', at: [0, 0], size: [1, 1] }
  ]
}
const list = logic.buildWorkspaces(state, names, address => address === '0xa' ? 'toplevel-a' : null)
assertDeepEqual(list.map(ws => ws.id), [1, 2], 'workspaces with windows and the visible one are shown, special ones are not')
assert(list[1].focused && !list[0].focused, 'the focused workspace is marked')
assertDeepEqual(list[0].windows.map(w => w.address), ['0xa', '0xb'], 'hidden windows are left out and floating ones come last')
assertDeepEqual([list[0].windows[1].x, list[0].windows[1].w], [0.5, 0.5], 'windows are placed as fractions of their scaled monitor')
assertEqual(list[0].windows[0].wayland, 'toplevel-a', 'a window gets its toplevel for the preview')
assertEqual(list[0].windows[1].label, '~', 'a terminal window is labelled by its directory')

const one = logic.layoutFor(1, 1600, 900, 20, 30, 16 / 9)
assertEqual(one.cols, 1, 'one workspace is one column')
assert(one.cardW <= 1600 * 0.42 + 0.001, 'a lone card stays a reasonable size')
assertEqual(logic.layoutFor(6, 1600, 900, 20, 30, 16 / 9).cols, 3, 'six workspaces fit in three columns')

assertEqual(logic.moveSelection(0, 1, 0, 3, 5), 1, 'right moves to the next card')
assertEqual(logic.moveSelection(1, 0, 1, 3, 5), 4, 'down moves a row')
assertEqual(logic.moveSelection(4, 0, 1, 3, 5), 4, 'moving off the grid stays put')
assertEqual(logic.moveSelection(0, -1, 0, 3, 5), 0, 'moving before the first card stays put')

assertEqual(logic.cycleSelection(1, 1, 3), 2, 'Tab selects the next workspace')
assertEqual(logic.cycleSelection(2, 1, 3), 0, 'Tab wraps from the last workspace to the first')
assertEqual(logic.cycleSelection(0, -1, 3), 2, 'Shift + Tab wraps from the first workspace to the last')
assertEqual(logic.cycleSelection(0, -4, 3), 2, 'Tabs pressed while opening are counted')
assertEqual(logic.cycleSelection(0, 1, 0), 0, 'no workspaces leaves nothing to select')

const cards = [{ id: 1, focused: true }, { id: 2, focused: false }]
assertEqual(logic.commitTarget(true, cards, 1).id, 2, 'letting go of Super goes to the selected workspace')
assertEqual(logic.commitTarget(true, cards, 0), null, 'letting go on the current workspace stays put')
assertEqual(logic.commitTarget(false, cards, 1), null, 'letting go before the overview opened changes nothing')

let recent = []
for (const id of [1, 3, 5, 3, 2]) recent = logic.touchRecent(recent, id)
assertDeepEqual(recent, [2, 3, 5, 1], 'visits are kept most recent first, once each')
assertDeepEqual(logic.touchRecent(recent, -1), recent, 'special workspaces are not visits')
const visited = [1, 2, 3, 5, 7, 8].map(id => ({ id, focused: id === 3 }))
assertDeepEqual(logic.sortByRecent(visited, recent).map(w => w.id), [3, 2, 5, 1, 7, 8],
  'cards: the current one, then by visit, then unvisited ones by number')
assertEqual(logic.cycleSelection(0, 1, 6), 1, 'the first Tab selects the previous workspace')
assertEqual(logic.cycleSelection(0, -1, 6), 5, 'the first Shift + Tab selects the least recent')

assertEqual(logic.highlightIndex(2, -1), 2, 'without hover the keyboard selection is highlighted')
assertEqual(logic.highlightIndex(2, 0), 0, 'a hovered card is highlighted')
assert(!logic.pointerMoved(null, 5, 5, 4), 'no pointer yet is no movement')
assert(!logic.pointerMoved({ x: 100, y: 100 }, 103, 98, 4), 'a jitter of a few pixels is not a move')
assert(logic.pointerMoved({ x: 100, y: 100 }, 110, 100, 4), 'moving the pointer counts')
JS
