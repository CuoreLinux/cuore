#!/bin/bash
# Changing a scale or an
# arrangement writes monitors.lua, which makes Hyprland reload, and the watcher
# answers a reload by applying the remembered setup. So the setup has to be
# saved before monitors.lua is written, or the reload puts the old places back
# over the new scale. And the rules are given in an order in which no step in
# between overlaps.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home/.config/hypr" "$tmp/home/.local/state/cuore"
lua="$tmp/home/.config/hypr/monitors.lua"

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
# Stands in for the real command: at each save it keeps a copy of monitors.lua
# as it is at that moment, which is what a reload would find.
cat >"$tmp/bin/cuore-hyprland-monitor-setup" <<'SH'
#!/bin/bash
[[ $1 == save ]] || exit 0
n=$(find "$SAVES" -name 'at-save-*' | wc -l)
cp "$HOME/.config/hypr/monitors.lua" "$SAVES/at-save-$((n + 1))"
SH
cat >"$tmp/bin/cuore-notification-send" <<'SH'
#!/bin/bash
exit 0
SH
chmod +x "$tmp/bin/"*

run() {
  rm -rf "$tmp/saves" "$tmp/eval"
  mkdir "$tmp/saves"
  cp "$lua" "$tmp/before.lua"
  HOME="$tmp/home" FAKE_MONITORS="$tmp/monitors" FAKE_EVAL="$tmp/eval" SAVES="$tmp/saves" \
    PATH="$tmp/bin:$ROOT/bin:$PATH" "$@" >/dev/null
}

# The big screen above, the laptop below it. SCALE is the big screen's, and Y
# the laptop's place under it.
desk() {
  jq -cn --argjson scale "$1" --argjson y "$2" '[
    {name: "HDMI-A-1", description: "Dell Inc. DELL U2715H X", width: 2560, height: 1440, refreshRate: 60.0,
     scale: $scale, x: 0, y: 0, transform: 0, disabled: false, focused: true},
    {name: "eDP-1", description: "Lenovo Group Limited 0x40A9", width: 1920, height: 1080, refreshRate: 60.0,
     scale: 1.6, x: 200, y: $y, transform: 0, disabled: false, focused: false}]' >"$tmp/monitors"
  printf '%s\n' \
    'local cuore_gdk_scale = 1' \
    'local cuore_monitor_scale = 1.6' \
    'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = cuore_monitor_scale })' \
    "hl.monitor({ output = \"HDMI-A-1\", mode = \"2560x1440@60\", position = \"0x0\", scale = $1 })" \
    "hl.monitor({ output = \"eDP-1\", mode = \"preferred\", position = \"200x$2\", scale = 1.6 })" >"$lua"
}

# From 1.6 to 1.25 the big screen grows from 900 to 1152 high.
desk 1.6 900
run "$ROOT/bin/cuore-hyprland-monitor-scaling" 1.25
[[ -f $tmp/saves/at-save-1 ]] || fail "a scale change saves the setup"
cmp -s "$tmp/saves/at-save-1" "$tmp/before.lua" ||
  fail "a scale change saves the setup before it writes monitors.lua" "$(diff "$tmp/before.lua" "$tmp/saves/at-save-1" || true)"
grep -q 'output = "HDMI-A-1".*scale = 1.25 ' "$lua" || fail "a scale change still writes the scale" "$(cat "$lua")"
grep -q 'output = "eDP-1".*position = "200x1152"' "$lua" || fail "a scale change still writes the places" "$(cat "$lua")"
pass "a scale change saves the setup before it writes monitors.lua"

statements=$(cat "$tmp/eval")
[[ $statements == *'output = "eDP-1"'*'position = "200x1152"'*'output = "HDMI-A-1"'*'scale = 1.25'* ]] ||
  fail "a screen that grows has its neighbour moved away first" "$statements"
pass "a screen that grows has its neighbour moved away first"

# And back: from 1.25 to 1.6 it shrinks, so it goes first.
desk 1.25 1152
run "$ROOT/bin/cuore-hyprland-monitor-scaling" 1.6
statements=$(cat "$tmp/eval")
[[ $statements == *'output = "HDMI-A-1"'*'scale = 1.6'*'output = "eDP-1"'*'position = "200x900"'* ]] ||
  fail "a screen that shrinks is scaled before its neighbour follows" "$statements"
pass "a screen that shrinks is scaled before its neighbour follows"

# Without a rule of its own the screen takes the shared scale, and the file
# is written as well: saved first there too.
desk 1.6 900
sed -i '/output = "HDMI-A-1"/d; /output = "eDP-1"/d' "$lua"
jq -c '.[0:1]' "$tmp/monitors" >"$tmp/one" && mv "$tmp/one" "$tmp/monitors"
run "$ROOT/bin/cuore-hyprland-monitor-scaling" 1.25
cmp -s "$tmp/saves/at-save-1" "$tmp/before.lua" || fail "the shared scale is saved before monitors.lua is written"
grep -qx 'local cuore_monitor_scale = 1.25' "$lua" || fail "the shared scale is still written" "$(cat "$lua")"
pass "the shared scale is saved before monitors.lua is written"

desk 1.25 1152
run "$ROOT/bin/cuore-hyprland-monitor-arrange" eDP-1=424x1152
[[ -f $tmp/saves/at-save-1 ]] || fail "arranging saves the setup"
cmp -s "$tmp/saves/at-save-1" "$tmp/before.lua" ||
  fail "arranging saves the setup before it writes monitors.lua" "$(diff "$tmp/before.lua" "$tmp/saves/at-save-1" || true)"
grep -q 'output = "eDP-1".*position = "424x1152"' "$lua" || fail "arranging still writes monitors.lua" "$(cat "$lua")"
pass "arranging saves the setup before it writes monitors.lua"
