#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

stub_bin="$test_tmp/bin"
mkdir -p "$stub_bin"

# Every step cuore-update runs, recorded in order with the unattended flag it
# was handed. One of them can be told to fail.
steps=(
  cuore-update-lock
  cuore-update-requires-free-space
  cuore-update-confirm
  cuore-update-pkg-prune
  cuore-snapshot
  cuore-update-stay-awake
  cuore-update-dev
  cuore-update-keyring
  cuore-update-system-pkgs
  cuore-migrate
  cuore-hook
  cuore-update-aur-pkgs
  cuore-update-mise
  cuore-update-orphan-pkgs
  cuore-update-analyze-logs
  cuore-update-status
  cuore-update-restart
  sudo
)

for step in "${steps[@]}"; do
  cat >"$stub_bin/$step" <<'STUB'
#!/bin/bash
printf '%s unattended=%s\n' "${0##*/}" "${CUORE_UPDATE_UNATTENDED:-}" >>"$STEP_LOG"
[[ ${FAILING_STEP:-} != "${0##*/}" ]] || exit 1
STUB
  chmod +x "$stub_bin/$step"
done

# CUORE_UPDATE_LOGGED stands in for the script(1) wrapper the update re-execs
# itself under; the stubbed lock reports itself already held.
run_update() {
  : >"$test_tmp/steps"
  STEP_LOG="$test_tmp/steps" \
    FAILING_STEP="${FAILING_STEP:-}" \
    CUORE_UPDATE_LOGGED=1 \
    PATH="$stub_bin:$PATH" \
    bash "$ROOT/bin/cuore-update" "$@" >"$test_tmp/out" 2>"$test_tmp/err"
}

steps_run() {
  cut -d' ' -f1 "$test_tmp/steps"
}

# Every step of a whole update, in order. $1 asks for the one a person confirms.
# Stay Awake bookends the work, so it is here twice.
expected_steps() {
  printf '%s\n' \
    cuore-update-lock \
    cuore-update-requires-free-space \
    ${1:+cuore-update-confirm} \
    cuore-update-pkg-prune \
    cuore-snapshot \
    cuore-update-stay-awake \
    cuore-update-dev \
    cuore-update-keyring \
    cuore-update-system-pkgs \
    cuore-migrate \
    cuore-update-aur-pkgs \
    cuore-update-orphan-pkgs \
    sudo \
    cuore-hook \
    cuore-update-mise \
    cuore-update-analyze-logs \
    cuore-update-status \
    cuore-update-stay-awake \
    cuore-update-restart
}

run_update -y || fail "an update where everything works reports a failure"
diff <(expected_steps) <(steps_run) >"$test_tmp/order" ||
  fail "an update where everything works does not run every step in order" "$(cat "$test_tmp/order")"
pass "an update where every step works runs all of them, in order"

grep -q '^cuore-update-system-pkgs unattended=1$' "$test_tmp/steps" ||
  fail "-y does not mark the update unattended"
run_update </dev/null || fail "a confirmed update reports a failure"
diff <(expected_steps confirmed) <(steps_run) >"$test_tmp/order" ||
  fail "a confirmed update runs a different set of steps" "$(cat "$test_tmp/order")"
grep -q '^cuore-update-system-pkgs unattended=$' "$test_tmp/steps" ||
  fail "an update a person confirmed is treated as unattended"
pass "-y is what marks an update unattended, not the update itself"

# Migrations ship with the packages the upgrade installs and are written against
# them. Running them against what is still on disk is the failure this ordering
# exists to prevent, so the update stops where the packages did.
if FAILING_STEP=cuore-update-system-pkgs run_update -y; then
  fail "an update whose packages did not upgrade passes for a whole one"
fi
for step in cuore-migrate cuore-hook cuore-update-aur-pkgs cuore-update-restart; do
  if grep -q "^$step " "$test_tmp/steps"; then
    fail "a blocked package upgrade still runs $step"
  fi
done
pass "a blocked package upgrade stops the update before it migrates"

# The user's own hook and mise tools come after sudo forgets the password (D172).
grep -qx '  sudo -k' "$ROOT/bin/cuore-update" || fail "the update invalidates sudo before user code runs"
pass "user-controlled update steps run after sudo is invalidated"
