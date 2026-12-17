#!/bin/bash
# On a ThinkPad the firmware changes the keyboard light itself and
# sends no key, so no binding runs. The watcher that sees the change has to
# show the on-screen indicator; a level set by software must not show a second.

source "$(dirname "$0")/base-test.sh"

tmp=$(mktemp -d)
sync_pid=""
cleanup() {
  [[ -n $sync_pid ]] && kill "$sync_pid" 2>/dev/null
  rm -rf "$tmp"
}
trap cleanup EXIT

led="$tmp/leds/tpacpi::kbd_backlight"
mkdir -p "$led" "$tmp/bin" "$tmp/run"
echo 2 >"$led/max_brightness"
echo 0 >"$led/brightness"
echo 0 >"$led/brightness_hw_changed"
cat >"$tmp/bin/cuore-osd" <<'SH'
#!/bin/bash
echo "$*" >>"$FAKE_DIR/osd.log"
SH
chmod +x "$tmp/bin/cuore-osd"
: >"$tmp/osd.log"

FAKE_DIR="$tmp" CUORE_LEDS="$tmp/leds" XDG_RUNTIME_DIR="$tmp/run" CUORE_KEYBOARD_LIGHT_INTERVAL=0.05 \
  PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-keyboard-light-sync" &
sync_pid=$!

wait_for_lines() {
  local want=$1 deadline=$((SECONDS + 5))
  while ((SECONDS < deadline)); do
    (($(wc -l <"$tmp/osd.log") >= want)) && return 0
    sleep 0.05
  done
  return 1
}

sleep 0.3
[[ ! -s "$tmp/osd.log" ]] || fail "nothing is shown before the key is used" "$(cat "$tmp/osd.log")"

# The key: the firmware sets the level and the kernel counts it.
echo 1 >"$led/brightness"
echo 1 >"$led/brightness_hw_changed"
wait_for_lines 1 || fail "the key shows the indicator"
[[ $(sed -n 1p "$tmp/osd.log") == "-i keyboard -p 50" ]] || fail "the indicator shows the new level" "$(cat "$tmp/osd.log")"

echo 2 >"$led/brightness"
echo 2 >"$led/brightness_hw_changed"
wait_for_lines 2 || fail "the key shows the indicator again"
[[ $(sed -n 2p "$tmp/osd.log") == "-i keyboard -p 100" ]] || fail "the indicator shows the top level" "$(cat "$tmp/osd.log")"
pass "the keyboard's own key shows the indicator with the new level"

# Software (the bindings, the lock's blank) changes brightness only.
echo 0 >"$led/brightness"
sleep 0.4
(($(wc -l <"$tmp/osd.log") == 2)) || fail "a level set by software shows no second indicator" "$(cat "$tmp/osd.log")"
pass "a level set by software shows no second indicator"

# At boot the service has almost no environment: no CUORE_PATH, which the
# indicator needs to reach the shell. The watcher has to supply it.
kill "$sync_pid" 2>/dev/null
wait "$sync_pid" 2>/dev/null || true
cat >"$tmp/bin/cuore-osd" <<'SH'
#!/bin/bash
echo "path=${CUORE_PATH:-unset}" >>"$FAKE_DIR/osd.log"
SH
: >"$tmp/osd.log"
echo 0 >"$led/brightness_hw_changed"
env -i FAKE_DIR="$tmp" CUORE_LEDS="$tmp/leds" XDG_RUNTIME_DIR="$tmp/run" CUORE_KEYBOARD_LIGHT_INTERVAL=0.05 \
  PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-keyboard-light-sync" &
sync_pid=$!
sleep 0.3
echo 1 >"$led/brightness_hw_changed"
wait_for_lines 1 || fail "the key shows the indicator when the service has no environment"
[[ $(sed -n 1p "$tmp/osd.log") == "path=/usr/share/cuore" ]] ||
  fail "the indicator is given CUORE_PATH when the service has none" "$(cat "$tmp/osd.log")"
pass "started without CUORE_PATH the watcher still reaches the shell"
