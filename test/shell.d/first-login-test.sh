#!/bin/bash
# The login screen shows on every boot (no auto-login anywhere), and first login
# invites fingerprint setup when there's a reader, once, after the welcome.

# The fake commands' bodies expand when they run, not when they're written.
# shellcheck disable=SC2016

source "$(dirname "$0")/base-test.sh"

# No shipped code turns auto-login on. Removing a leftover drop-in is fine.
writers=$(cd "$ROOT" && grep -rlF '[Autologin]' install.sh bin install default config 2>/dev/null || true)
[[ -z $writers ]] || fail "nothing writes an SDDM auto-login" "$writers"
pass "no auto-login: the login screen shows on every boot"

# The invitation guards on the real /etc/pam.d path, which can't be faked.
if [[ -f /etc/pam.d/cuore-lock-fingerprint ]]; then
  pass "first-login fingerprint test skipped: fingerprint auth already set up here"
  exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/cuore/install/user/first-run"

fake() { printf '#!/bin/bash\n%s\n' "$2" >"$tmp/bin/$1" && chmod +x "$tmp/bin/$1"; }
fake cuore-provision-user ':'
fake cuore-hook-install ':'
fake cuore-notification-wait ':'
fake cuore-hw-fingerprint '[[ -f $TEST_READER ]]'
fake cuore-notification-send 'while (($#)); do [[ $1 == -g ]] && { shift 2; echo "$1" >>"$TEST_LOG"; break; }; shift; done'

# Only the two notifications under test are real; the other steps touch the
# session (units, GNOME settings, Wi-Fi) and are no-ops here.
first_run="$tmp/cuore/install/user/first-run"
for step in "$ROOT"/install/user/first-run/*; do
  printf ':\n' >"$first_run/${step##*/}"
done
cp "$ROOT/install/user/first-run/welcome.sh" "$ROOT/install/user/first-run/setup-fingerprint.hook" "$first_run/"

first_login() { # home
  HOME=$1 CUORE_PATH="$tmp/cuore" PATH="$tmp/bin:$ROOT/bin:$PATH" TEST_LOG="$1/log" \
    TEST_READER="$tmp/reader" bash "$ROOT/bin/cuore-provision-first-run" >/dev/null
}

mkdir -p "$tmp/no-reader"
first_login "$tmp/no-reader"
grep -qx 'Learn Keybindings' "$tmp/no-reader/log" || fail "first login shows the welcome"
grep -q 'Fingerprint' "$tmp/no-reader/log" && fail "no fingerprint invitation without a reader"
pass "no fingerprint invitation without a reader"

touch "$tmp/reader"
mkdir -p "$tmp/reader-home"
first_login "$tmp/reader-home"
[[ $(cat "$tmp/reader-home/log") == $'Learn Keybindings\nSetup Fingerprint Reader' ]] ||
  fail "first login invites fingerprint setup after the welcome" "$(cat "$tmp/reader-home/log")"
[[ -f $tmp/reader-home/.local/state/cuore/done/first-run-user ]] || fail "first login completes"
HOME="$tmp/reader-home" PATH="$tmp/bin:$ROOT/bin:$PATH" TEST_LOG="$tmp/reader-home/log" TEST_READER="$tmp/reader" \
  bash "$first_run/setup-fingerprint.hook"
[[ $(grep -c Fingerprint "$tmp/reader-home/log") -eq 1 ]] || fail "the invitation is shown once, not again after an update"
pass "first login invites fingerprint setup once when there's a reader"
