#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/base-test.sh"

script="$ROOT/bin/cuore-sudo-passwordless"
tmpfiles_file="$ROOT/etc/tmpfiles.d/cuore-nopasswd-sudo.conf"
test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

mock_bin="$test_tmp/bin"
grant="$test_tmp/grant"
calls="$test_tmp/calls"
mkdir -p "$mock_bin"

cat >"$mock_bin/gum" <<'SH'
#!/bin/bash
exit 0
SH

cat >"$mock_bin/systemctl" <<'SH'
#!/bin/bash

printf 'systemctl %s\n' "$*" >>"$TEST_CALLS"
[[ ${1:-} == "is-active" && ${TEST_TIMER_ACTIVE:-false} == "true" ]]
SH

cat >"$mock_bin/sudo" <<'SH'
#!/bin/bash

printf 'sudo %s\n' "$*" >>"$TEST_CALLS"

case ${1:-} in
test)
  [[ ${2:-} == "-f" && -f $TEST_GRANT ]]
  ;;
tee)
  /usr/bin/tee "$TEST_GRANT"
  ;;
chmod)
  /usr/bin/chmod "$2" "$TEST_GRANT"
  ;;
systemd-run)
  [[ ${TEST_FAIL_SYSTEMD_RUN:-false} != "true" ]]
  ;;
rm)
  /usr/bin/rm -f -- "$TEST_GRANT"
  ;;
systemctl)
  exit 0
  ;;
*)
  echo "unexpected sudo command: $*" >&2
  exit 90
  ;;
esac
SH

# visudo -c checks the staged rule; TEST_FAIL_VISUDO makes it reject it.
cat >"$mock_bin/visudo" <<'SH'
#!/bin/bash
[[ ${TEST_FAIL_VISUDO:-false} != "true" ]] || exit 1
grep -qE '^[a-z_][a-z0-9_.$-]* ALL=\(ALL\) NOTAFTER=[0-9]{14}Z NOPASSWD: ALL$' "${@: -1}"
SH

chmod +x "$mock_bin/gum" "$mock_bin/sudo" "$mock_bin/systemctl" "$mock_bin/visudo"

run_command() {
  TEST_CALLS="$calls" TEST_GRANT="$grant" PATH="$mock_bin:$PATH" USER=alice \
    "$script" "$@"
}

: >"$calls"
enable_output=$(run_command 15)
[[ -f $grant ]] || fail "successful timer setup leaves the passwordless sudo grant enabled"
[[ $(cat "$grant") =~ ^alice\ ALL=\(ALL\)\ NOTAFTER=([0-9]{14})Z\ NOPASSWD:\ ALL$ ]] ||
  fail "the enabled grant belongs to the current user and carries its deadline (D171)" "$(cat "$grant")"
notafter=${BASH_REMATCH[1]}
deadline=$(date -u -d "${notafter:0:8} ${notafter:8:2}:${notafter:10:2}:${notafter:12:2}" +%s)
((deadline > EPOCHSECONDS + 14 * 60 && deadline <= EPOCHSECONDS + 15 * 60)) ||
  fail "sudo stops honouring the grant 15 minutes from now" "$notafter"
grep -qE '^sudo systemd-run --on-calendar=@[0-9]+ .* rm -f -- /etc/sudoers.d/99-cuore-nopasswd-alice$' "$calls" ||
  fail "enabling arms a wall-clock expiry timer" "$(cat "$calls")"
timer_at=$(grep -oE -- '--on-calendar=@[0-9]+' "$calls" | head -n 1 | cut -d@ -f2)
((timer_at == deadline)) || fail "the timer fires at the rule's own deadline" "$timer_at vs $deadline"
[[ $enable_output == *"automatically disable in 15 minutes"* ]] ||
  fail "success is reported after the timer is armed" "$enable_output"
pass "enabling arms expiry before reporting success"

: >"$calls"
rm -f "$grant"
if TEST_FAIL_VISUDO=true run_command 15 >/dev/null 2>&1; then
  fail "a rule visudo rejects is not installed"
fi
[[ ! -e $grant ]] || fail "a rule visudo rejects leaves no grant"
! grep -q '^sudo tee' "$calls" || fail "a rule visudo rejects is never written" "$(cat "$calls")"
for minutes in 0 1441 abc -5; do
  if run_command "$minutes" >/dev/null 2>&1; then fail "$minutes minutes is refused"; fi
done
[[ ! -e $grant ]] || fail "a refused duration grants nothing"
pass "only a valid rule for 1 to 1440 minutes is installed"

: >"$calls"
rm -f "$grant"
if failure_output=$(TEST_FAIL_SYSTEMD_RUN=true run_command 15 2>&1); then
  fail "enabling fails when the expiry timer cannot be armed"
fi
[[ ! -e $grant ]] || fail "timer setup failure revokes the new passwordless sudo grant"
[[ $failure_output == *"Revoking access now"* ]] ||
  fail "timer setup failure explains the fail-closed revocation" "$failure_output"
[[ $failure_output != *"Passwordless sudo has been ENABLED"* ]] ||
  fail "timer setup failure does not report that passwordless sudo was enabled" "$failure_output"
pass "timer setup failure revokes a new grant"

: >"$calls"
printf 'alice ALL=(ALL) NOTAFTER=20260101000000Z NOPASSWD: ALL\n' >"$grant"
if update_output=$(TEST_TIMER_ACTIVE=true TEST_FAIL_SYSTEMD_RUN=true run_command 30 2>&1); then
  fail "updating fails when the replacement expiry timer cannot be armed"
fi
[[ ! -e $grant ]] || fail "timer update failure revokes the existing passwordless sudo grant"
[[ $update_output != *"timer updated"* ]] ||
  fail "timer update failure does not report success" "$update_output"
pass "timer update failure revokes the existing grant"

mapfile -t tmpfiles_rules < <(grep -vE '^[[:space:]]*(#|$)' "$tmpfiles_file")
(( ${#tmpfiles_rules[@]} == 1 )) ||
  fail "passwordless sudo ships one tmpfiles rule" "${tmpfiles_rules[*]}"

fake_root="$test_tmp/root"
sudoers_dir="$fake_root/etc/sudoers.d"
mkdir -p "$sudoers_dir"
grant_names=(alice buildbot-2 user.123 'service$')
for grant_name in "${grant_names[@]}"; do
  touch "$sudoers_dir/99-cuore-nopasswd-$grant_name"
done
touch "$sudoers_dir/cuore-dns"

systemd-tmpfiles --root="$fake_root" --remove --inline "${tmpfiles_rules[@]}"
[[ -f $sudoers_dir/99-cuore-nopasswd-alice ]] ||
  fail "boot-only cleanup leaves a live grant alone outside boot"

systemd-tmpfiles --root="$fake_root" --remove --boot --inline "${tmpfiles_rules[@]}"
for grant_name in "${grant_names[@]}"; do
  stale_grant="$sudoers_dir/99-cuore-nopasswd-$grant_name"
  [[ ! -e $stale_grant ]] || fail "boot cleanup removes every generated grant" "$stale_grant"
done
[[ -f $sudoers_dir/cuore-dns ]] || fail "boot cleanup preserves unrelated sudoers rules"
pass "systemd-tmpfiles removes generated grants only during boot"
