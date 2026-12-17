#!/bin/bash
# A shortcut that runs a menu action (the theme picker, the background picker,
# a reminder) summons it. With "toggle", pressing it while the menu was open only
# closed the menu and the action never ran (D197).

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

run_node_test <<'JS'
const fs = require('fs')
const menu = requireFromRoot('shell/plugins/menu/MenuModel.js')
const list = menu.parseMenuJsonc(fs.readFileSync(path.join(root, 'default/cuore/cuore-menu.jsonc'), 'utf8'))
const parsed = { items: {}, order: [] }
for (const item of list) { parsed.items[item.id] = item; parsed.order.push(item.id) }
const dir = path.join(root, 'default/hypr/bindings')
const bindings = fs.readdirSync(dir).map(function(file) { return fs.readFileSync(path.join(dir, file), 'utf8') }).join('\n')

const routes = []
const pattern = /cuore-menu (toggle|summon) ([a-z0-9.-]+)/g
let match
while ((match = pattern.exec(bindings)) !== null) routes.push({ verb: match[1], route: match[2] })
assert(routes.length >= 8, 'the shortcuts that open the menu were found')

const actions = []
for (const entry of routes) {
  const item = parsed.items[menu.resolveRoute(parsed.items, parsed.order, entry.route)]
  if (!item || !item.action || item.kind !== 'action') continue
  actions.push(entry.route)
  assertEqual(entry.verb, 'summon', 'the shortcut for the action "' + entry.route + '" summons it')
}
for (const route of ['theme', 'background']) assert(actions.indexOf(route) !== -1, route + ' is a shortcut to an action')
JS
pass "shortcuts to menu actions run them even while the menu is open"
