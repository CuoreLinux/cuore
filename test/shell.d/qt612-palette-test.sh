#!/bin/bash
# Qt 6.12's QtQuick has its own Color type, which shadows the shell's Color
# singleton: a bare Color.x then reads Qt's type and the whole shell loses its
# colors (D149). Every QML file qualifies it as Commons.Color, and imports
# qs.Commons as Commons to do so.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

bare=$(find "$ROOT/shell" "$ROOT/default" "$ROOT/test" -name '*.qml' -print0 |
  xargs -0 grep -nP '(?<![\w.])Color\.(?=[A-Za-z_])' | grep -v '/Commons/Color.qml:' || true)
[[ -z $bare ]] || fail "no QML reads the palette as a bare Color" "$bare"
pass "no QML reads the palette as a bare Color"

unimported=()
while IFS= read -r -d '' file; do
  grep -q 'Commons\.Color\.' "$file" || continue
  grep -qx 'import qs.Commons as Commons' "$file" || unimported+=("$file")
done < <(find "$ROOT/shell" "$ROOT/test" -name '*.qml' -print0)
((${#unimported[@]} == 0)) || fail "every file using Commons.Color imports qs.Commons as Commons" "${unimported[*]}"
pass "every file using Commons.Color imports qs.Commons as Commons"
