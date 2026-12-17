#!/bin/bash
# An app's shortcuts exist only while it is installed (D93), so Super + K lists
# only what is there, and cuore choose reloads Hyprland after a change.

# The fake commands' bodies expand when they run, not when they're written.
# shellcheck disable=SC2016

source "$(dirname "$0")/base-test.sh"
require_command lua
LUA=$(command -v lua)

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/path" "$tmp/home/.local/share/applications"

bindings() { # PATH for the config
  HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$1" "$LUA" - <<'LUA'
package.path = os.getenv("CUORE_PATH") .. "/?.lua;" .. package.path
hl = {
  dsp = { exec_cmd = function(command) return command end },
  bind = function(keys, dispatcher, opts) print(keys .. "\t" .. ((opts or {}).description or "")) end,
}
require("default.hypr.helpers")
require("default.hypr.bindings.applications")
LUA
}

out=$(bindings "$tmp/path")
for always in "SUPER + RETURN	Terminal" "SUPER + SHIFT + RETURN	Browser" "SUPER + SHIFT + N	Editor"; do
  grep -qF "$always" <<<"$out" || fail "the terminal, browser and editor keys are always there" "$out"
done
for app in Music Obsidian Signal Docker Tmux Claude YouTube "File manager"; do
  grep -q "	$app\$" <<<"$out" && fail "no shortcut for an app that isn't installed: $app" "$out"
done
pass "a fresh install has no app shortcuts"

touch "$tmp/path/spotify" "$tmp/path/nautilus"
: >"$tmp/home/.local/share/applications/Claude.desktop"
out=$(bindings "$tmp/path")
grep -qF "SUPER + SHIFT + M	Music" <<<"$out" || fail "an installed app gets its shortcut" "$out"
grep -qF "SUPER + SHIFT + A	Claude" <<<"$out" || fail "an installed web app gets its shortcut" "$out"
grep -qF "SUPER + SHIFT + F	File manager" <<<"$out" || fail "an installed file manager gets its shortcut" "$out"
grep -q "	Obsidian$\|	YouTube$" <<<"$out" && fail "other apps still have none" "$out"
pass "installed apps and web apps get their shortcuts, and only they do"

mkdir -p "$tmp/home/.local/bin"
touch "$tmp/home/.local/bin/herdr"
grep -qF "SUPER + CTRL + RETURN	Herdr" <<<"$(bindings "$tmp/path")" || fail "a command in ~/.local/bin counts as installed"
pass "a command in ~/.local/bin counts as installed"

# cuore choose reloads Hyprland once something changed.
grep -q 'hyprctl reload' "$ROOT/bin/cuore-choose" || fail "cuore choose reloads Hyprland after a change"
pass "cuore choose reloads Hyprland after a change"

# Web apps open in an installed Chromium-based browser, else in whatever browser
# there is; with no browser at all, Install > Browser is offered.
mkdir -p "$tmp/fakes" "$tmp/sys" "$tmp/apps"
for tool in bash env sed head cat; do
  ln -s "$(command -v "$tool")" "$tmp/sys/$tool"
done
fake() { printf '#!/bin/bash\n%s\n' "$2" >"$tmp/fakes/$1" && chmod +x "$tmp/fakes/$1"; }
fake xdg-settings 'echo "${TEST_DEFAULT_BROWSER:-}"'
fake xdg-mime 'echo ""'
fake setsid 'echo "open $*" >>"$TEST_LOG"'
fake cuore-launch-browser 'echo "browser $*" >>"$TEST_LOG"'
fake cuore-notification-send 'echo "notify $*" >>"$TEST_LOG"'
fake cuore-menu 'echo "menu $*" >>"$TEST_LOG"'
launch() { # command args...
  : >"$tmp/log"
  HOME="$tmp/home" CUORE_APPLICATION_DIRS="$tmp/apps" PATH="$tmp/fakes:$tmp/sys" TEST_LOG="$tmp/log" \
    bash "$ROOT/bin/$1" "${@:2}"
}

launch cuore-launch-webapp https://example.com/
[[ $(cat "$tmp/log") == "browser https://example.com/" ]] || fail "with no Chromium-based browser a web app opens in the default browser" "$(cat "$tmp/log")"
printf '[Desktop Entry]\nExec=/fake/brave %%U\n' >"$tmp/apps/brave-browser.desktop"
TEST_DEFAULT_BROWSER=firefox.desktop launch cuore-launch-webapp https://example.com/
[[ $(cat "$tmp/log") == "open uwsm-app -- /fake/brave --app=https://example.com/" ]] ||
  fail "a web app finds an installed Chromium-based browser when the default isn't one" "$(cat "$tmp/log")"
pass "web apps use any installed Chromium-based browser, else the default browser"

launch cuore-launch-browser https://example.com/
if ! { grep -q '^notify .*No browser yet' "$tmp/log" && grep -qx 'menu summon install.browser' "$tmp/log"; }; then
  fail "with no browser the browser key offers Install > Browser" "$(cat "$tmp/log")"
fi
pass "with no browser the browser key offers Install > Browser"

# Menu entries for one app appear only with that app.
menu="$ROOT/default/cuore/cuore-menu.jsonc"
for entry in learn.tmux-keybindings:tmux learn.herdr-keybindings:herdr update.config.tmux:tmux trigger.share:localsend; do
  grep -q "\"${entry%%:*}\": {[^}]*\"when\":\"cuore-cmd-present ${entry#*:}\"" "$menu" ||
    fail "the ${entry%%:*} menu entry appears only with ${entry#*:}"
done
pass "menu entries for one app appear only with that app"

# Cuore's own launchers (imv, mpv, foot) follow their apps too (D100).
mkdir -p "$tmp/rsys" "$tmp/rbin" "$tmp/rhome"
for tool in bash env sed head cat cp rm cmp mkdir; do
  ln -s "$(command -v "$tool")" "$tmp/rsys/$tool"
done
printf '#!/bin/bash\n' >"$tmp/rbin/update-desktop-database"
chmod +x "$tmp/rbin/update-desktop-database"
refresh() {
  HOME="$tmp/rhome" CUORE_PATH="$ROOT" PATH="$tmp/rbin:$ROOT/bin:$tmp/rsys" bash "$ROOT/bin/cuore-refresh-applications"
}
apps="$tmp/rhome/.local/share/applications"
mkdir -p "$apps"
cp "$ROOT/applications/imv.desktop" "$ROOT/applications/mpv.desktop" "$apps/"
printf '[Desktop Entry]\nName=My mpv\nExec=mpv\n' >"$apps/mpv.desktop"
refresh
[[ ! -e $apps/imv.desktop ]] || fail "a launcher goes when its app isn't installed"
[[ $(grep '^Name=' "$apps/mpv.desktop") == "Name=My mpv" ]] || fail "a user's own edited launcher stays"
printf '#!/bin/bash\n' >"$tmp/rbin/imv"
chmod +x "$tmp/rbin/imv"
refresh
cmp -s "$ROOT/applications/imv.desktop" "$apps/imv.desktop" || fail "a launcher comes when its app is installed"
grep -q 'cuore-refresh-applications' "$ROOT/bin/cuore-choose" || fail "cuore choose refreshes the launchers after a change"
pass "Cuore's own launchers come and go with their apps, and a user's edited one stays"

# The dictation icon in the bar needs Voxtype (D105).
mkdir -p "$tmp/vbin" "$tmp/vsys"
ln -s "$(command -v bash)" "$tmp/vsys/bash"
status=$(PATH="$tmp/vbin:$ROOT/bin:$tmp/vsys" bash "$ROOT/bin/cuore-voxtype-status")
[[ $status == *'"class": "absent"'* ]] || fail "without Voxtype the dictation status says so" "$status"
grep -q 'inactiveText: state === "absent" ? "" :' "$ROOT/shell/plugins/bar/indicators/Dictation.qml" ||
  fail "the bar hides the dictation icon without Voxtype"
pass "the dictation icon only appears with Voxtype installed"
