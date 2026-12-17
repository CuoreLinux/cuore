#!/bin/bash
# The Display panel turns a display on and off with hl.monitor through
# `hyprctl eval`: `hyprctl keyword` is rejected under the Lua config and exits 0,
# so the toggle silently did nothing (D170). The output name is escaped for the
# Lua string, since a headless output can be given any name.

source "$(dirname "$0")/base-test.sh"

panel="$ROOT/shell/plugins/panels/monitor/Panel.qml"
toggle=$(sed -n '/function toggleDisplay(/,/^  }/p' "$panel")
[[ -n $toggle ]] || fail "the Display panel has a display toggle"
! grep -q '"keyword"' <<<"$toggle" || fail "the toggle doesn't use hyprctl keyword"
grep -qF 'actionProc.command = ["hyprctl", "eval", expr]' <<<"$toggle" || fail "the toggle uses hyprctl eval"
grep -qF "name.replace(/[\\\\\"]/g, \"\\\\\$&\")" <<<"$toggle" || fail "the output name is escaped for Lua"
grep -qF 'disabled = false' <<<"$toggle" || fail "turning a display on clears a disabled rule"

pass "the Display panel's toggle reaches Hyprland and escapes the output name"
