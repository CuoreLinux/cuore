#!/bin/bash
# The menu's card keeps the height of the menu it opened on, so it stays still
# while drilling down. Opened straight into a short submenu (Super + Alt + Space
# with few apps), Back showed the parent through that short card. Going up to a
# parent that was never shown fits the card to it (D194).

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

run_node_test <<'JS'
const fs = require('fs')
const menu = requireFromRoot('shell/plugins/menu/MenuModel.js')
const qml = fs.readFileSync(path.join(root, 'shell/plugins/menu/Menu.qml'), 'utf8')

// A 675 px screen, 10 px gaps, 100 px of card around the rows, at most 70 %.
const fit = (top, ceiling, natural) => menu.fitCardToMenu(top, ceiling, natural, 675, 100, 10, 472)

assertDeepEqual(fit(250, 150, 420), { cardTop: 78, maxRowsHeight: 420 },
  'a taller parent lifts the ceiling and sits centred, as if opened first')
assertDeepEqual(fit(60, 150, 420), { cardTop: 60, maxRowsHeight: 420 },
  'a top that already leaves room stays where it is')
assertDeepEqual(fit(250, 150, 900), { cardTop: 52, maxRowsHeight: 472 },
  'a parent taller than the screen allows stops at the limit and folds')
assertDeepEqual(fit(250, 300, 200), { cardTop: 250, maxRowsHeight: 300 },
  'a shorter parent changes nothing')
assertDeepEqual(fit(-1, -1, 420), { cardTop: -1, maxRowsHeight: -1 },
  'a card that was never frozen is left to centre itself')
const fitted = fit(250, 150, 420)
assert(fitted.cardTop + 100 + fitted.maxRowsHeight <= 675 - 10, 'the fitted card ends above the bottom gap')

assert(/root\.setActiveMenu\(\(active && active\.parent\) \? active\.parent : "root", false\)\s*\n\s*panel\.fitCardToMenu\(root\.fullRowListHeight\(\)\)/.test(qml),
  'Back to a parent that was never shown fits the card to it')
assert(!/root\.setActiveMenu\(previous, false\)\s*\n\s*panel\.fitCardToMenu/.test(qml),
  'Back to a menu already shown keeps the card as it was')
assert(/maxRowsHeight = fitted\.maxRowsHeight\s*\n\s*cardTop = fitted\.cardTop/.test(qml), 'the panel takes both fitted values')
JS
pass "the menu card fits a parent it was not opened on"
