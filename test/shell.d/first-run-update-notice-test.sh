#!/bin/bash
# The first-login "Update System" notice (D166): it appears only when update
# checks are switched on and updates are really waiting; with checks off, the
# mirrors aren't even asked.

source "$(dirname "$0")/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT
mkdir -p "$test_tmp/bin"
cat >"$test_tmp/bin/checkupdates" <<'SH'
#!/bin/bash
echo checked >>"$CHECK_LOG"
[[ $UPDATES == yes ]] && { echo "linux 1-1 -> 1-2"; exit 0; }
exit 2
SH
cat >"$test_tmp/bin/cuore-notification-send" <<'SH'
#!/bin/bash
echo "$*" >>"$NOTICE_LOG"
SH
chmod +x "$test_tmp/bin/"*

run() { # checks-on(yes/no) updates(yes/no)
  local home="$test_tmp/home-$1-$2"
  rm -rf "$home"
  mkdir -p "$home/.local/state/cuore/toggles"
  [[ $1 == yes ]] && touch "$home/.local/state/cuore/toggles/update-check"
  : >"$test_tmp/checks" && : >"$test_tmp/notices"
  HOME=$home UPDATES=$2 CHECK_LOG="$test_tmp/checks" NOTICE_LOG="$test_tmp/notices" \
    PATH="$test_tmp/bin:$ROOT/bin:$PATH" bash -c "
      eval \"\$(sed -n '/^notify_update() {/,/^}/p' '$ROOT/install/user/first-run/wifi.sh')\"
      notify_update"
}

run no yes
[[ ! -s $test_tmp/checks ]] || fail "with update checks off, the mirrors aren't asked"
[[ ! -s $test_tmp/notices ]] || fail "with update checks off, no notice"
run yes no
[[ ! -s $test_tmp/notices ]] || fail "with nothing to update, no notice"
run yes yes
grep -q 'Update System' "$test_tmp/notices" || fail "with checks on and updates waiting, the notice shows"

pass "the update notice shows only when checks are on and updates are waiting"
