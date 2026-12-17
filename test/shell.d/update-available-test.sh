#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

stub_bin="$test_tmp/bin"
git_log="$test_tmp/git.log"
mkdir -p "$stub_bin"

cat >"$stub_bin/checkupdates" <<'SH'
#!/bin/bash
case "${TEST_CHECKUPDATES:-updates}" in
  updates)
    printf 'linux 6.1-1 -> 6.1-2\ncuore 4.0.0-1 -> 4.0.1-1\ncuore-settings 4.0.0-1 -> 4.0.1-1\ncuore-dev 4.1.0-1 -> 4.1.1-1\ncuore-settings-dev 4.1.0-1 -> 4.1.1-1\n'
    exit 0
    ;;
  none)
    exit 2
    ;;
  fail)
    echo "check failed" >&2
    exit 1
    ;;
esac
SH
chmod +x "$stub_bin/checkupdates"

cat >"$stub_bin/pacman" <<'SH'
#!/bin/bash
case "$1" in
  -Qq)
    case "${TEST_INSTALLED_PACKAGE:-cuore}" in
      cuore)
        [[ $2 == "cuore" ]]; exit $?
        ;;
      cuore-dev)
        [[ $2 == "cuore-dev" ]]; exit $?
        ;;
      both)
        [[ $2 == "cuore" || $2 == "cuore-dev" ]]; exit $?
        ;;
      none)
        exit 1
        ;;
    esac
    ;;
esac
exit 0
SH
chmod +x "$stub_bin/pacman"

cat >"$stub_bin/git" <<'SH'
#!/bin/bash

printf '%s\n' "$*" >>"$TEST_GIT_LOG"

[[ $1 == "-C" ]] || exit 1
shift 2

case "$1" in
  fetch)
    [[ ${TEST_GIT_FETCH:-ok} == "ok" ]]
    ;;
  rev-parse)
    case "$2" in
      --is-inside-work-tree)
        [[ ${TEST_GIT_CHECKOUT:-yes} == "yes" ]] || exit 1
        echo true
        ;;
      --abbrev-ref)
        [[ ${TEST_GIT_UPSTREAM:-origin/quattro} != "none" ]] || exit 1
        echo "${TEST_GIT_UPSTREAM:-origin/quattro}"
        ;;
      *)
        exit 1
        ;;
    esac
    ;;
  rev-list)
    echo "${TEST_GIT_BEHIND:-0}"
    ;;
  *)
    exit 1
    ;;
esac
SH
chmod +x "$stub_bin/git"

run_checker() {
  CUORE_PATH="${TEST_CUORE_PATH:-/usr/share/cuore}" \
    CUORE_PACMAN_LOG="${TEST_PACMAN_LOG:-$fresh_log}" \
    TEST_GIT_LOG="$git_log" \
    PATH="$stub_bin:$PATH" \
    "$ROOT/bin/cuore-update-available"
}

capture_checker() {
  local stdout_file="$1"
  local stderr_file="$2"
  shift 2

  set +e
  (
    export "$@"
    run_checker
  ) >"$stdout_file" 2>"$stderr_file"
  local status=$?
  set -e
  return "$status"
}

stdout="$test_tmp/stdout"
stderr="$test_tmp/stderr"

# pacman's log, as the checker reads it: updated today, updated ten days ago,
# and installed ten days ago and never updated.
stamp() { date -d "$1" +%Y-%m-%dT%H:%M:%S%z; }
fresh_log="$test_tmp/fresh.log"
stale_log="$test_tmp/stale.log"
never_log="$test_tmp/never.log"
printf '[%s] [PACMAN] starting full system upgrade\n' "$(stamp '20 days ago')" "$(stamp '1 hour ago')" >"$fresh_log"
printf '[%s] [PACMAN] starting full system upgrade\n' "$(stamp '40 days ago')" "$(stamp '10 days ago')" >"$stale_log"
printf '[%s] [PACMAN] Running pacstrap\n[%s] [ALPM] installed linux\n' "$(stamp '10 days ago')" "$(stamp '10 days ago')" >"$never_log"

if capture_checker "$stdout" "$stderr" TEST_CHECKUPDATES=updates TEST_INSTALLED_PACKAGE=cuore; then
  status=0
else
  status=$?
fi
[[ $status -eq 0 ]] || fail "update checker exits successfully when cuore update is available"
grep -q '^cuore ' "$stdout" || fail "update checker prints cuore updates"
! grep -q '^cuore-settings ' "$stdout" || fail "update checker ignores cuore-settings updates"
! grep -q '^linux ' "$stdout" || fail "update checker ignores non-Cuore package updates"
! grep -q '^cuore-dev ' "$stdout" || fail "update checker ignores cuore-dev when cuore is installed"
pass "update checker detects installed cuore package updates"

if capture_checker "$stdout" "$stderr" TEST_CHECKUPDATES=updates TEST_INSTALLED_PACKAGE=none; then
  status=0
else
  status=$?
fi
[[ $status -eq 1 ]] || fail "update checker exits non-zero when no Cuore package is installed"
[[ ! -s $stderr ]] || fail "update checker is quiet when no Cuore package is installed"
pass "update checker ignores systems without cuore installed"

if capture_checker "$stdout" "$stderr" TEST_CHECKUPDATES=none TEST_INSTALLED_PACKAGE=cuore; then
  status=0
else
  status=$?
fi
[[ $status -eq 1 ]] || fail "update checker exits non-zero when no updates are available"
grep -q '^Cuore is up to date$' "$stdout" || fail "update checker prints up-to-date message"
pass "update checker reports up-to-date Cuore packages"

: >"$git_log"
if capture_checker "$stdout" "$stderr" \
  TEST_CHECKUPDATES=none \
  TEST_INSTALLED_PACKAGE=none \
  TEST_CUORE_PATH="$test_tmp/checkout" \
  TEST_GIT_BEHIND=2; then
  status=0
else
  status=$?
fi
[[ $status -eq 0 ]] || fail "update checker exits successfully when dev commits are available"
grep -Fx 'cuore-dev-checkout 2 new commits on origin/quattro' "$stdout" >/dev/null ||
  fail "update checker reports available dev commits" "$(cat "$stdout")"
grep -Fx -- "-C $test_tmp/checkout fetch --quiet" "$git_log" >/dev/null ||
  fail "update checker fetches the dev checkout upstream" "$(cat "$git_log")"
pass "update checker detects new commits in the dev checkout"

if capture_checker "$stdout" "$stderr" \
  TEST_CHECKUPDATES=none \
  TEST_INSTALLED_PACKAGE=none \
  TEST_CUORE_PATH="$test_tmp/checkout" \
  TEST_GIT_BEHIND=0; then
  status=0
else
  status=$?
fi
[[ $status -eq 1 ]] || fail "update checker exits non-zero when the dev checkout is current"
grep -q '^Cuore is up to date$' "$stdout" || fail "update checker reports a current dev checkout"
pass "update checker ignores a current dev checkout"

if capture_checker "$stdout" "$stderr" \
  TEST_CHECKUPDATES=none \
  TEST_INSTALLED_PACKAGE=none \
  TEST_CUORE_PATH="$test_tmp/checkout" \
  TEST_GIT_BEHIND=1 \
  TEST_GIT_FETCH=fail; then
  status=0
else
  status=$?
fi
[[ $status -eq 0 ]] || fail "update checker uses cached upstream state when fetch fails"
grep -Fx 'cuore-dev-checkout 1 new commit on origin/quattro' "$stdout" >/dev/null ||
  fail "update checker reports cached dev commits after a fetch failure" "$(cat "$stdout")"
[[ ! -s $stderr ]] || fail "update checker keeps dev fetch failures quiet" "$(cat "$stderr")"
pass "update checker uses cached dev state when fetching is unavailable"

# Arch packages waiting on a system that has not been updated for a
# week light the indicator too, with no new Cuore.
cat >"$stub_bin/checkupdates" <<'SH'
#!/bin/bash
case "${TEST_CHECKUPDATES:-updates}" in
  arch) printf 'linux 6.1-1 -> 6.1-2\nmesa 1-1 -> 1-2\ncuore-settings 4.0.0-1 -> 4.0.1-1\n' ;;
  one) printf 'linux 6.1-1 -> 6.1-2\n' ;;
  *) exit 2 ;;
esac
SH

status=0
capture_checker "$stdout" "$stderr" TEST_CHECKUPDATES=arch TEST_INSTALLED_PACKAGE=cuore TEST_PACMAN_LOG="$stale_log" || status=$?
[[ $status -eq 0 && $(cat "$stdout") == "system 2 packages to update, last updated 10 days ago" ]] ||
  fail "a system ten days behind is reported, counting only packages that are not Cuore's" "$status $(cat "$stdout")"
status=0
capture_checker "$stdout" "$stderr" TEST_CHECKUPDATES=one TEST_INSTALLED_PACKAGE=cuore TEST_PACMAN_LOG="$never_log" || status=$?
[[ $status -eq 0 && $(cat "$stdout") == "system 1 package to update, last updated 10 days ago" ]] ||
  fail "a system never updated counts from the day it was installed" "$status $(cat "$stdout")"
pass "update checker reports Arch updates on a system a week behind"

status=0
capture_checker "$stdout" "$stderr" TEST_CHECKUPDATES=arch TEST_INSTALLED_PACKAGE=cuore TEST_PACMAN_LOG="$fresh_log" || status=$?
[[ $status -eq 1 ]] || fail "a system updated today is not reported for Arch updates" "$(cat "$stdout")"
status=0
capture_checker "$stdout" "$stderr" TEST_CHECKUPDATES=none TEST_INSTALLED_PACKAGE=cuore TEST_PACMAN_LOG="$stale_log" || status=$?
[[ $status -eq 1 ]] || fail "an old update with nothing waiting is not reported" "$(cat "$stdout")"
status=0
capture_checker "$stdout" "$stderr" TEST_CHECKUPDATES=arch TEST_INSTALLED_PACKAGE=cuore TEST_PACMAN_LOG="$test_tmp/no-such.log" || status=$?
[[ $status -eq 1 ]] || fail "without pacman's log nothing is claimed" "$(cat "$stdout")"
pass "update checker stays quiet when the system is recent or nothing waits"

# The periodic check still makes no request the user has not asked for.
cat >"$stub_bin/cuore-toggle-enabled" <<'SH'
#!/bin/bash
exit 1
SH
chmod +x "$stub_bin/cuore-toggle-enabled"
: >"$test_tmp/asked"
cat >"$stub_bin/checkupdates" <<SH
#!/bin/bash
echo asked >>"$test_tmp/asked"
printf 'linux 6.1-1 -> 6.1-2\n'
SH
status=0
CUORE_PATH=/usr/share/cuore CUORE_PACMAN_LOG="$stale_log" PATH="$stub_bin:$ROOT/bin:$PATH" \
  "$ROOT/bin/cuore-update-available" --auto >"$stdout" 2>"$stderr" || status=$?
[[ $status -eq 1 && ! -s $test_tmp/asked ]] || fail "with automatic checks off the repositories are not asked" "$status"
pass "with automatic checks off nothing is checked"

