#!/bin/bash
# A changed login shell reaches the next session without a restart.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fakes="$tmp/bin"
mkdir -p "$fakes"
log="$tmp/log"

cat >"$fakes/getent" <<'FAKE'
#!/bin/bash
echo "alex:x:1000:1000::/home/alex:$ACCOUNT_SHELL"
FAKE
cat >"$fakes/systemctl" <<'FAKE'
#!/bin/bash
if [[ $* == "--user show-environment" ]]; then
  printf 'PATH=/usr/bin\nSHELL=%s\n' "$SESSION_SHELL"
else
  echo "systemctl $*" >>"$LOG"
fi
FAKE
cat >"$fakes/dbus-update-activation-environment" <<'FAKE'
#!/bin/bash
echo "dbus $*" >>"$LOG"
FAKE
chmod +x "$fakes"/*

sync_shell() { # account shell, session shell
  : >"$log"
  ACCOUNT_SHELL=$1 SESSION_SHELL=$2 LOG="$log" PATH="$fakes:$PATH" "$ROOT/bin/cuore-session-shell-sync"
}

sync_shell /bin/sh /usr/bin/bash
[[ $(cat "$log") == $'systemctl --user set-environment SHELL=/bin/sh\ndbus SHELL=/bin/sh' ]] ||
  fail "a changed login shell is given to the session" "$(cat "$log")"
pass "a changed login shell is given to the session"

sync_shell /bin/sh /bin/sh
[[ ! -s $log ]] || fail "an unchanged shell changes nothing" "$(cat "$log")"
sync_shell /no/such/shell /usr/bin/bash
[[ ! -s $log ]] || fail "a shell that does not exist is not handed on" "$(cat "$log")"
sync_shell "" /usr/bin/bash
[[ ! -s $log ]] || fail "an account without a shell changes nothing" "$(cat "$log")"
pass "nothing changes when the shell is the same, missing or empty"

# The session runs it after the imports that carry the old value, in one
# command: commands started on their own run side by side.
grep -qE 'import-environment [^"]*; dbus-update-activation-environment --systemd --all; cuore-session-shell-sync"' \
  "$ROOT/default/hypr/autostart.lua" || fail "the session syncs the shell after importing its environment"
[[ $(grep -c 'import-environment\|dbus-update-activation-environment' "$ROOT/default/hypr/autostart.lua") == 1 ]] ||
  fail "the imports run only in that one command"
pass "the session syncs the shell after importing its environment"
