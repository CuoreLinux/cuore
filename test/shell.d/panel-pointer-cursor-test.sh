#!/bin/bash
source "$(dirname "$0")/base-test.sh"

# A control the pointer has left must not stay highlighted. Panels
# share one highlight between the keyboard cursor and the pointer; Ui/Panel.qml
# drops it when the pointer leaves, and every hover site has to report there.

run_node_test <<'JS'
const fs = require('fs')

const base = fs.readFileSync(path.join(root, 'shell/Ui/Panel.qml'), 'utf8')
assert(/function pointerHover\(over\)/.test(base) && /function keyCursorUsed\(\)/.test(base),
  'the panel base owns the pointer and keyboard cursor rules')

const catcher = fs.readFileSync(path.join(root, 'shell/Ui/PanelKeyCatcher.qml'), 'utf8')
assert(/if \(panel\) panel\.keyCursorUsed\(\)/.test(catcher), 'the key catcher tells its panel about every key')

const dirs = [path.join(root, 'shell/plugins/panels'), path.join(root, 'shell/plugins/agents')]
const panels = []
for (const dir of dirs) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const file = entry.isDirectory() ? path.join(dir, entry.name, 'Panel.qml') : path.join(dir, entry.name)
    if (path.basename(file) === 'Panel.qml' && fs.existsSync(file)) panels.push(file)
  }
}
assert(panels.length >= 9, 'the panels are found')

let sites = 0
for (const file of panels) {
  const name = path.relative(root, file)
  const text = fs.readFileSync(file, 'utf8')
  const lines = text.split('\n')

  assert(!/^\s*property bool cursorActive\b/m.test(text), `${name} uses the base's cursorActive, not its own`)
  if (/PanelKeyCatcher \{/.test(text)) {
    assert(/PanelKeyCatcher \{\n\s*id: \w+\n\s*panel: root\n/.test(text), `${name} gives its key catcher the panel`)
  }

  lines.forEach((line, i) => {
    const at = `${name}:${i + 1}`
    // The next few lines belong to the handler; enough to see what it does.
    const body = lines.slice(i, i + 8).join('\n')
    const placesCursor = /cursorActive = true|set\w*Cursor\(|focusHero\(/.test(body)

    if (/^\s*onHovered: function\(/.test(line) && placesCursor) {
      sites++
      assert(/root\.pointerHover\(\w+\)/.test(lines.slice(i, i + 2).join('\n')), `${at} reports enter and leave`)
    }
    if (/^\s*on(HoveredChanged|ContainsMouseChanged):/.test(line) && placesCursor) {
      sites++
      assert(/root\.pointerHover\((hovered|containsMouse)\)/.test(line), `${at} reports enter and leave`)
    }
    if (/^\s*onEntered:/.test(line) && placesCursor) {
      sites++
      assert(/root\.pointerHover\(true\)/.test(lines.slice(i, i + 2).join('\n')), `${at} reports the enter`)
      const after = lines.slice(i, i + 8).join('\n')
      assert(/onExited: root\.pointerHover\(false\)/.test(after), `${at} reports the leave`)
    }
  })
}
assert(sites >= 30, `the hover sites are found (${sites})`)
pass(`all ${sites} hover sites in ${panels.length} panels report enter and leave`)
JS

require_compositor "panel pointer cursor runtime test"

if ! command -v quickshell >/dev/null 2>&1; then
  pass "quickshell not installed; skipping panel pointer cursor runtime test"
  exit 0
fi

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
ln -s "$ROOT/shell/Ui" "$TMPDIR/Ui"
ln -s "$ROOT/shell/Commons" "$TMPDIR/Commons"

cat >"$TMPDIR/shell.qml" <<'QML'
import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

ShellRoot {
  id: root

  property var steps: []
  property int at: 0

  function fail(message) {
    console.log("RESULT fail " + message)
    Qt.quit()
  }

  // Each step acts, then the check runs after the deferred drop has had its turn.
  function next() {
    if (at >= steps.length) { console.log("RESULT pass"); Qt.quit(); return }
    var step = steps[at++]
    step.act()
    settle.check = step
    settle.restart()
  }

  Timer {
    id: settle
    interval: 30
    property var check: null
    onTriggered: {
      if (panel.cursorActive !== check.want) { root.fail(check.name + ": cursorActive is " + panel.cursorActive); return }
      root.next()
    }
  }

  function enter() { panel.pointerHover(true); panel.cursorActive = true }

  Component.onCompleted: {
    steps = [
      { name: "the pointer on a control lights it", want: true, act: function() { root.enter() } },
      { name: "the pointer leaving drops the highlight", want: false, act: function() { panel.pointerHover(false) } },
      { name: "moving to the next control, enter reported first", want: true,
        act: function() { root.enter(); root.enter(); panel.pointerHover(false) } },
      { name: "leaving that one too drops it", want: false, act: function() { panel.pointerHover(false) } },
      { name: "moving to the next control, leave reported first", want: true,
        act: function() { root.enter(); panel.pointerHover(false); root.enter() } },
      { name: "a key takes the highlight over; the pointer leaving keeps it", want: true,
        act: function() { panel.keyCursorUsed(); panel.pointerHover(false) } },
      { name: "a keyboard highlight survives a stray leave", want: true, act: function() { panel.pointerHover(false) } },
      { name: "nested controls: leaving the inner one keeps it", want: true,
        act: function() { panel.cursorActive = false; root.enter(); root.enter(); panel.pointerHover(false) } },
      { name: "nested controls: leaving both drops it", want: false, act: function() { panel.pointerHover(false) } }
    ]
    Qt.callLater(next)
  }

  Panel { id: panel }
}
QML

output=$(timeout 20 quickshell -p "$TMPDIR" --no-color 2>&1) || {
  printf '%s\n' "$output" >&2
  fail "panel pointer cursor fixture exits cleanly"
}
if ! grep -q "RESULT pass" <<<"$output"; then
  printf '%s\n' "$output" >&2
  fail "the pointer's highlight leaves with the pointer, the keyboard's stays"
fi
pass "the pointer's highlight leaves with the pointer, the keyboard's stays"
