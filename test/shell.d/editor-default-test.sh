#!/bin/bash
# Cuore picks no editor for you (D89): with none chosen, nothing is guessed. The
# keybinding offers the choice (or the Install menu when no editor is
# installed), a terminal caller gets a message, and a chosen editor opens.

# The fake commands' bodies expand when they run, not when they're written.
# shellcheck disable=SC2016

source "$(dirname "$0")/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/sys" "$tmp/home"
# Only the fakes and a few basic tools are on PATH, so no editor installed on
# this machine counts as installed here.
for tool in bash env cat mkdir dirname; do
  ln -s "$(command -v "$tool")" "$tmp/sys/$tool"
done
fake() { printf '#!/bin/bash\n%s\n' "$2" >"$tmp/bin/$1" && chmod +x "$tmp/bin/$1"; }
fake cuore-menu 'echo "menu $*" >>"$TEST_LOG"'
fake setsid 'echo "open $*" >>"$TEST_LOG"'
fake cuore-launch-tui 'echo "tui $*" >>"$TEST_LOG"'
fake cuore-notification-send ':'

run() { # command args...
  : >"$tmp/log"
  HOME="$tmp/home" PATH="$tmp/bin:$ROOT/bin:$tmp/sys" TEST_LOG="$tmp/log" "$ROOT/bin/$1" "${@:2}"
}

[[ -z $(run cuore-default-editor) ]] || fail "no default editor until one is chosen"
pass "no default editor until one is chosen"

run cuore-launch-editor notes.txt
[[ $(cat "$tmp/log") == "menu summon install.editor" ]] || fail "with no editor installed the keybinding opens Install > Editor" "$(cat "$tmp/log")"
pass "with no editor installed the keybinding opens Install > Editor"

fake zeditor ':'
run cuore-launch-editor notes.txt
[[ $(cat "$tmp/log") == "menu summon setup.default.editor" ]] || fail "with an editor installed but none chosen the keybinding offers the choice" "$(cat "$tmp/log")"
pass "with an editor installed but none chosen the keybinding offers the choice"

set +e
message=$(run cuore-launch-editor --inline notes.txt 2>&1)
status=$?
set -e
[[ $status == 1 && $message == *"No editor is chosen"* && ! -s $tmp/log ]] ||
  fail "a terminal caller with no editor chosen gets a message, not a guess" "$status $message $(cat "$tmp/log")"
pass "a terminal caller with no editor chosen gets a message, not a guess"

run cuore-default-editor zed
[[ $(run cuore-default-editor) == zeditor ]] || fail "the chosen editor is remembered"
run cuore-launch-editor notes.txt
[[ $(cat "$tmp/log") == "open uwsm-app -- zeditor -- notes.txt" ]] || fail "the chosen editor opens" "$(cat "$tmp/log")"
pass "the chosen editor opens"
