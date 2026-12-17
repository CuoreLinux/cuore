#!/bin/bash
source "$(dirname "$0")/base-test.sh"

run_node_test <<'JS'
const fs = require('fs')

const backgroundQml = fs.readFileSync(path.join(root, 'shell/plugins/background/Background.qml'), 'utf8')

assert(
  /theme=\$\(cuore-theme-switcher\); \[\[ -n \$theme \]\] && cuore-theme-set \\"\$theme\\" >\/dev\/null 2>&1 &/.test(backgroundQml),
  'background theme switcher starts theme application asynchronously after selection'
)

assert(
  backgroundQml.includes('pendingThemeFallbackTimer.restart()') &&
    backgroundQml.includes('pendingThemeFallbackTimer.stop()') &&
    backgroundQml.includes('id: pendingThemeFallbackTimer') &&
    !backgroundQml.includes('pendingThemeVersion !== backgroundVersion'),
  'background theme transition applies pending colors even if image reveal stalls'
)

// Every theme's first background has the same path (cuore D181), so the base
// image has to be loaded by path and version, and every change of what is
// displayed has to go through display(), which bumps the version.
assert(
  /source: root\.displayedUrl\(\)/.test(backgroundQml) &&
    /function displayedUrl\(\) \{[^}]*"\?v=" \+ displayedVersion/.test(backgroundQml),
  'the base background is loaded by path and version'
)

assert(
  /function display\(path\) \{\s*displayedBackground = path\s*displayedVersion \+= 1\s*\}/.test(backgroundQml) &&
    (backgroundQml.match(/displayedBackground = /g) || []).length === 1,
  'the displayed background only changes through display(), which bumps the version'
)
JS
