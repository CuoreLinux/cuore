#!/bin/bash
# The sound a notification makes. The player is faked; nothing is
# heard and nothing outside a throwaway folder is touched.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/sounds"
touch "$tmp/sounds/message.oga" "$tmp/sounds/alarm-clock-elapsed.oga"
# shellcheck disable=SC2016 # the fake player's own text
printf '%s\n' '#!/bin/bash' 'printf "%s\n" "$@" >"$CUORE_TEST_PLAYED"' >"$tmp/bin/pw-play"
chmod +x "$tmp/bin/pw-play"

play() {
  rm -f "$tmp/played"
  CUORE_SOUNDS_DIR="$tmp/sounds" CUORE_TEST_PLAYED="$tmp/played" PATH="$tmp/bin:$ROOT/bin:$PATH" \
    "$ROOT/bin/cuore-notification-sound" "$@"
}

play
[[ $(tail -n 1 "$tmp/played") == "$tmp/sounds/message.oga" ]] || fail "with no name the message sound plays"
grep -qx 'Notification' "$tmp/played" || fail "the sound is played in the notification role"
pass "the default sound is the theme's message sound"

play alarm-clock-elapsed
[[ $(tail -n 1 "$tmp/played") == "$tmp/sounds/alarm-clock-elapsed.oga" ]] || fail "a named sound plays"
pass "a named sound plays"

play no-such-sound
[[ ! -e $tmp/played ]] || fail "a sound the theme lacks plays nothing"
pass "a missing sound is not an error"

status=0
play '../../etc/passwd' 2>/dev/null || status=$?
[[ $status == 2 && ! -e $tmp/played ]] || fail "a name that is not a plain theme name is refused" "status $status"
pass "a path is refused"

# A due reminder is heard: normal urgency and the alarm sound.
grep -qF -- '-u normal --sound alarm-clock-elapsed "Reminder"' "$ROOT/bin/cuore-reminder" ||
  fail "a due reminder asks for normal urgency and the alarm sound"
pass "a due reminder asks to be heard"

# The service plays through this command, only for a notification that is new
# on screen, and the theme is installed.
service="$ROOT/shell/plugins/notifications/Service.qml"
grep -qF 'Quickshell.execDetached(["cuore-notification-sound", name])' "$service" ||
  fail "the notification service plays through cuore-notification-sound"
[[ $(grep -cE '^[[:space:]]+playSoundFor\(notification\)$' "$service") == 1 ]] ||
  fail "the sound is played in one place: a notification new on screen"
grep -qx 'sound-theme-freedesktop' "$ROOT/install/cuore-base.packages" || fail "the sound theme is installed"
pass "the service plays the sound once, from the installed theme"
