#!/bin/bash
# Mouse and touchpad speed, scrolling and tapping are picked in
# Setup > Mouse and Touchpad. cuore-pointer-settings keeps the picks as data,
# default/hypr/pointer-settings.lua applies them after the user's input.lua,
# and the menu shows what is in force.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home"
file="$tmp/home/.local/state/cuore/toggles/hypr/pointer-settings"
menu="$ROOT/default/cuore/cuore-menu.jsonc"

cat >"$tmp/bin/hyprctl" <<'SH'
#!/bin/bash
case "$1 ${2:-}" in
  "getoption input:sensitivity") echo "float: 0.000000" ;;
  "getoption input:accel_profile") echo "str: ${FAKE_ACCEL:-adaptive}" ;;
  "getoption input:scroll_factor") echo "float: 1.000000" ;;
  "getoption input:natural_scroll") echo "bool: false" ;;
  "getoption input:touchpad:scroll_factor") echo "float: 0.500000" ;;
  "getoption input:touchpad:tap-to-click") echo "bool: true" ;;
  "getoption input:touchpad:disable_while_typing") echo "bool: true" ;;
  "reload ") echo reload >>"$FAKE_LOG" ;;
  *) exit 1 ;;
esac
SH
cat >"$tmp/bin/cuore-hw-touchpad" <<'SH'
#!/bin/bash
[[ -n ${FAKE_TOUCHPAD-set} ]] || exit 0
printf '%s\n' "${FAKE_TOUCHPAD:-syna0001:00-06cb:ce67-touchpad}"
SH
chmod +x "$tmp/bin/hyprctl" "$tmp/bin/cuore-hw-touchpad"
run() { HOME="$tmp/home" FAKE_LOG="$tmp/log" PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-pointer-settings" "$@"; }

# Nothing picked: the command reports what Hyprland has.
[[ $(run get mouse.speed) == 0 ]] || fail "an unpicked speed is read from Hyprland" "$(run get mouse.speed)"
[[ $(run get touchpad.scroll) == 0.5 ]] || fail "an unpicked scroll speed is read from Hyprland"
[[ $(run get mouse.acceleration) == true ]] || fail "acceleration is on while the profile is adaptive"
[[ $(FAKE_ACCEL=flat run get mouse.acceleration) == false ]] || fail "acceleration is off while the profile is flat"
[[ $(run get touchpad.speed) == mouse ]] || fail "the touchpad follows the mouse speed until it gets its own"
run is mouse.scroll 1 || fail "the menu can tick the value in force"
run is mouse.scroll 1.0 || fail "the tick does not depend on how the number is written"
! run is mouse.scroll 2 || fail "the menu ticks only the value in force"
[[ ! -e $file ]] || fail "reading writes nothing"
pass "unpicked settings are read from Hyprland"

# A pick is stored as data and applied by a reload.
run set mouse.speed 0.30
run set touchpad.scroll 0.7
[[ $(cat "$file") == $'mouse.speed=0.3\ntouchpad.scroll=0.7' ]] || fail "picks are stored one per line" "$(cat "$file")"
[[ $(wc -l <"$tmp/log") == 2 ]] || fail "each pick reloads Hyprland"
run set mouse.speed -0.6
[[ $(grep -c '^mouse.speed=' "$file") == 1 && $(run get mouse.speed) == -0.6 ]] || fail "a second pick replaces the first" "$(cat "$file")"
run toggle touchpad.tap
[[ $(run get touchpad.tap) == false ]] || fail "a switch turns off what Hyprland had on"
run toggle touchpad.tap
[[ $(run get touchpad.tap) == true ]] || fail "a switch turns on again"
pass "picks are stored as data and applied by a reload"

# The touchpad's own speed is set on the device, by a name kept as data.
run set touchpad.speed 0.3
grep -qx 'touchpad.device=syna0001:00-06cb:ce67-touchpad' "$file" || fail "the touchpad's name is stored" "$(cat "$file")"
run is touchpad.speed 0.3 || fail "the menu ticks the touchpad's own speed"
run set touchpad.speed mouse
! grep -q '^touchpad.speed=' "$file" || fail "Same as Mouse removes the touchpad's own speed"
if FAKE_TOUCHPAD='' run set touchpad.speed 0.3 2>/dev/null; then fail "a touchpad speed needs a touchpad"; fi
! grep -q '^touchpad.speed=' "$file" || fail "no speed is stored without a touchpad"
if FAKE_TOUCHPAD=$'evil\tname' run set touchpad.speed 0.3 2>/dev/null; then fail "a name with control characters is refused"; fi
! grep -q 'evil' "$file" || fail "a refused name is not stored"
pass "the touchpad's speed is set on the device and its name kept as data"

# Bad values and unknown settings are refused, and nothing is stored.
before=$(cat "$file")
for bad in "mouse.speed 2" "mouse.speed fast" "mouse.scroll 0" "mouse.scroll -1" "touchpad.tap yes" "mouse.speed 0;reboot" "keyboard.speed 1" "mouse.speed mouse"; do
  # shellcheck disable=SC2086
  if run set $bad 2>/dev/null; then fail "set $bad is refused"; fi
done
[[ $(cat "$file") == "$before" ]] || fail "a refused value changes nothing" "$(cat "$file")"
if run toggle mouse.speed 2>/dev/null; then fail "only switches toggle"; fi
pass "values out of range and unknown settings are refused"

# The loader applies checked values only, and passes the name as a value.
apply() {
  HOME="$tmp/home" lua - "$ROOT" <<'LUA'
package.path = arg[1] .. "/?.lua;" .. package.path
local function dump(t, prefix)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys)
  for _, k in ipairs(keys) do
    local v = t[k]
    if type(v) == "table" then dump(v, prefix .. k .. ".") else print(prefix .. k .. "=" .. tostring(v)) end
  end
end
hl = {
  config = function(t) dump(t, "config ") end,
  device = function(t) dump(t, "device ") end,
}
require("default.hypr.pointer-settings")()
LUA
}
if command -v lua >/dev/null; then
  cat >"$file" <<'DATA'
mouse.speed=-0.3
mouse.acceleration=false
mouse.scroll=1.5
mouse.natural=true
touchpad.speed=0.3
touchpad.scroll=0.7
touchpad.tap=false
touchpad.typing=true
touchpad.device=syna "0001" }) os.execute("touch /tmp/pwned") --
DATA
  applied=$(apply) || fail "the loader runs"
  expected='config input.accel_profile=flat
config input.natural_scroll=true
config input.scroll_factor=1.5
config input.sensitivity=-0.3
config input.touchpad.disable_while_typing=true
config input.touchpad.scroll_factor=0.7
config input.touchpad.tap_to_click=false
device accel_profile=adaptive
device name=syna "0001" }) os.execute("touch /tmp/pwned") --
device sensitivity=0.3'
  [[ $applied == "$expected" ]] || fail "every pick reaches Hyprland, the touchpad keeps its acceleration, and the name stays a value" "$applied"

  cat >"$file" <<'DATA'
mouse.speed=9
mouse.scroll=fast
mouse.natural=yes
touchpad.scroll=0.5); os.exit(
touchpad.speed=0.3
bogus=1
DATA
  [[ -z $(apply) ]] || fail "values that fail the check are not applied, and a speed without a device name sets nothing" "$(apply)"
  rm -f "$file"
  [[ -z $(apply) ]] || fail "with nothing picked the loader does nothing"
  pass "the loader applies checked values and never runs the file as code"
fi
grep -qF 'require("default.hypr.pointer-settings")()' "$ROOT/default/hypr/toggles.lua" ||
  fail "the picks are applied after the user's own files"

# Reset removes every pick.
run set mouse.scroll 2
run reset
[[ ! -e $file ]] || fail "reset removes the picks"
pass "reset goes back to what the files say"

# The menu: every value it offers is one the command takes, and each row ticks.
grep -qF '"setup.pointer": {' "$menu" || fail "Setup has Mouse and Touchpad"
grep -qF '"setup.pointer.touchpad": {"icon":"󰟸","label":"Touchpad","when":"cuore-hw-touchpad"}' "$menu" ||
  fail "the touchpad block shows only with a touchpad"
count=0
while read -r setting value; do
  run set "$setting" "$value" || fail "the menu offers $setting $value, which the command refuses"
  grep -qF "\"checked\":\"cuore-pointer-settings is $setting $value\",\"action\":\"cuore-pointer-settings set $setting $value\"" "$menu" ||
    fail "the row for $setting $value ticks when it is in force"
  count=$((count + 1))
done < <(grep -oE '"action":"cuore-pointer-settings set [a-z.]+ [-a-z0-9.]+"' "$menu" | awk '{ print $3, $4 }' | tr -d '"')
((count == 19)) || fail "the menu offers 19 values" "$count"
for setting in mouse.acceleration mouse.natural touchpad.tap touchpad.typing; do
  grep -qF "\"checked\":\"cuore-pointer-settings is $setting true\",\"action\":\"cuore-pointer-settings toggle $setting\"" "$menu" ||
    fail "$setting is a switch in the menu"
done
grep -qF '"setup.pointer.touchpad.natural": {"icon":"󰍽","label":"Natural Scrolling","checked":"! cuore-hyprland-toggle-enabled ordinary-scroll","action":"cuore-hyprland-toggle ordinary-scroll"}' "$menu" ||
  fail "the touchpad's natural scrolling is the one existing switch"
grep -qF '"action":"cuore-pointer-settings reset"' "$menu" || fail "the menu can reset"
pass "the menu offers values the command takes and ticks the one in force"
