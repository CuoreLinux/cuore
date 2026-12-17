#!/bin/bash
# Pointer size (D146): cuore-display-cursor-size keeps the choice in
# ~/.config/cuore/cursor-size and applies it at once; Hyprland reads it at login;
# the display panel offers it.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home"
calls="$tmp/calls"
: >"$calls"

# Fakes record what would change; nothing touches the real session.
cat >"$tmp/bin/gsettings" <<EOF
#!/bin/bash
[[ \$1 == get ]] && { echo "'Adwaita'"; exit 0; }
echo "gsettings \$*" >>"$calls"
EOF
cat >"$tmp/bin/hyprctl" <<EOF
#!/bin/bash
echo "hyprctl \$*" >>"$calls"
EOF
chmod +x "$tmp/bin/"*

run() { HOME="$tmp/home" HYPRLAND_INSTANCE_SIGNATURE=test PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-display-cursor-size" "$@"; }

[[ $(run) == "Pointer size: 24 px" ]] || fail "the default pointer size is 24"
pass "the default pointer size is 24"

run 32 >/dev/null
[[ $(cat "$tmp/home/.config/cuore/cursor-size") == 32 ]] || fail "a size is kept in ~/.config/cuore/cursor-size"
grep -qx "gsettings set org.gnome.desktop.interface cursor-size 32" "$calls" || fail "GTK apps get the size" "$(cat "$calls")"
grep -qx "hyprctl setcursor Adwaita 32" "$calls" || fail "Hyprland gets the size at once" "$(cat "$calls")"
[[ $(run) == "Pointer size: 32 px" ]] || fail "the kept size is reported"
pass "a pointer size is kept and applied at once"

for bad in 15 97 abc 32.5; do
  if run "$bad" >/dev/null 2>&1; then fail "$bad is refused"; fi
  status=0
  run "$bad" >/dev/null 2>&1 || status=$?
  ((status == 2)) || fail "$bad is a usage error (exit 2)" "$status"
done
[[ $(cat "$tmp/home/.config/cuore/cursor-size") == 32 ]] || fail "a refused size changes nothing"
pass "sizes outside 16-96 are refused and change nothing"

run reset >/dev/null
[[ ! -e $tmp/home/.config/cuore/cursor-size ]] || fail "reset forgets the size"
[[ $(run) == "Pointer size: 24 px" ]] || fail "reset returns to 24"
pass "reset returns to the default"

# Hyprland reads the kept size at login: run envs.lua's cursor lines with a fake hl.
if command -v lua >/dev/null; then
  lua_size() {
    lua - "$ROOT/default/hypr/envs.lua" "$1" <<'LUA'
local envs, home = arg[1], arg[2]
local lines, keep = {}, false
for line in io.lines(envs) do
  if line:match("^%-%- Cursor size") then keep = true end
  if keep then lines[#lines + 1] = line end
  if keep and line:match('HYPRCURSOR_SIZE') then break end
end
local got = {}
local env = { hl = { env = function(k, v) got[k] = v end }, paths = { home = home },
  io = io, tonumber = tonumber, tostring = tostring, math = math }
assert(load(table.concat(lines, "\n"), "envs", "t", env))()
print(got.XCURSOR_SIZE .. " " .. got.HYPRCURSOR_SIZE)
LUA
  }
  [[ $(lua_size "$tmp/home") == "24 24" ]] || fail "without a choice Hyprland uses 24"
  printf '48\n' >"$tmp/home/.config/cuore/cursor-size"
  [[ $(lua_size "$tmp/home") == "48 48" ]] || fail "Hyprland uses the kept size"
  printf 'huge\n' >"$tmp/home/.config/cuore/cursor-size"
  [[ $(lua_size "$tmp/home") == "24 24" ]] || fail "a broken file falls back to 24"
  pass "Hyprland reads the kept pointer size at login"
fi

panel="$ROOT/shell/plugins/panels/monitor/Panel.qml"
grep -qF 'readonly property var pointerSizes: [24, 32, 48]' "$panel" || fail "the display panel offers 24, 32 and 48"
grep -qF '"POINTER SIZE"' "$panel" || fail "the display panel has a pointer size row"
grep -qF 'pointerSetProc.command = ["cuore-display-cursor-size", String(px)]' "$panel" ||
  fail "the display panel sets the size through cuore-display-cursor-size"
pass "the display panel offers the pointer size"
