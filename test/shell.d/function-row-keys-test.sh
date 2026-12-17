#!/bin/bash
# The function-row keys that had no action, and the airplane notice.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

media="$ROOT/default/hypr/bindings/media.lua"
voxtype="$ROOT/default/hypr/bindings/voxtype.lua"

grep -qF 'o.bind("XF86Display", "Display", "cuore-shell shell toggle cuore.monitor")' "$media" ||
  fail "the display key opens the display panel"
grep -qF 'o.bind("XF86NotificationCenter", "Show or hide waiting notifications", "cuore-shell notifications toggleHistory")' "$media" ||
  fail "the notification key opens and closes the notification history"
for key in XF86WLAN XF86RFKill; do
  grep -qF "o.bind(\"$key\", \"Airplane mode message\", \"cuore-airplane-notice\", { locked = true })" "$media" ||
    fail "the airplane key ($key) reports the result, on the lock screen too"
done
grep -qF 'o.bind("XF86PickupPhone", "Start dictation", "voxtype record start")' "$voxtype" ||
  fail "the pick-up key starts dictation where dictation is installed"
grep -qF 'o.bind("XF86HangupPhone", "Stop dictation", "voxtype record stop")' "$voxtype" ||
  fail "the hang-up key stops dictation where dictation is installed"
if grep -q '^[[:space:]]*o\.bind("XF86Favorites"' "$ROOT"/default/hypr/bindings/*.lua; then
  fail "the star key stays free for the user"
fi
pass "the function-row keys are bound by name"

# The airplane notice reports what the kernel did and switches nothing.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
cat >"$tmp/bin/rfkill" <<'SH'
#!/bin/bash
[[ $* == "-n -o TYPE,SOFT" ]] || { echo "rfkill was asked to do more than list: $*" >>"$CUORE_TEST_SENT"; exit 1; }
printf '%s\n' "$CUORE_TEST_RADIOS"
SH
cat >"$tmp/bin/cuore-notification-send" <<'SH'
#!/bin/bash
printf '%s\n' "$*" >>"$CUORE_TEST_SENT"
echo 7
SH
chmod +x "$tmp/bin/rfkill" "$tmp/bin/cuore-notification-send"

notice() {
  rm -f "$tmp/sent"
  CUORE_TEST_RADIOS="$1" CUORE_TEST_SENT="$tmp/sent" CUORE_AIRPLANE_NOTICE_DELAY=0 XDG_RUNTIME_DIR="$tmp" \
    PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-airplane-notice"
}

notice $'bluetooth blocked\nwlan blocked'
grep -qF 'Airplane mode on' "$tmp/sent" || fail "all radios off reads as airplane mode on" "$(cat "$tmp/sent")"
grep -q -- '-r 0 ' "$tmp/sent" || fail "the first notice replaces nothing"
pass "airplane mode on is reported"

notice $'bluetooth blocked\nwlan unblocked'
grep -qF 'Airplane mode off' "$tmp/sent" || fail "a radio back on reads as airplane mode off" "$(cat "$tmp/sent")"
grep -q -- '-r 7 ' "$tmp/sent" || fail "the next notice replaces the one before"
pass "airplane mode off is reported, in place of the earlier notice"

notice ''
[[ ! -e $tmp/sent ]] || fail "a machine with no radios gets no notice"
pass "no radios, no notice"

# The notification key closes the history it opened.
run_node_test <<'JS'
const notifications = requireFromRoot('shell/plugins/notifications/NotificationLogic.js')
assertEqual(notifications.historyKeyAction(false, 0), 'open', 'with nothing on screen the key opens the history')
assertEqual(notifications.historyKeyAction(true, 4), 'close', 'with the history on screen the key closes it')
assertEqual(notifications.historyKeyAction(false, 2), 'open', 'ordinary popups on screen do not count as the history')
assertEqual(notifications.historyKeyAction(true, 0), 'open', 'a history that has left the screen opens again')
JS
service="$ROOT/shell/plugins/notifications/Service.qml"
grep -qF 'function toggleHistory(): string' "$service" || fail "the shell offers toggleHistory"
grep -qF 'if (popupModel.count === 0) service.historyShown = false' "$service" ||
  fail "an empty screen ends the history"
[[ $(sed -n '/^  function replayHistory(raw) {/,/^  }/p' "$service" | grep -c 'service.historyShown = true') == 2 ]] ||
  fail "a replay marks the history as shown, empty or not, after it cleared the screen"
pass "the notification key closes the history it opened"
