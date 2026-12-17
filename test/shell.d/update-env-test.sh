#!/bin/bash
# cuore update works where no profile was read, such as a command over SSH
# (D163): it sets the packaged CUORE_PATH before anything uses it, and keeps
# one that is already set (a dev-linked checkout).

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

script="$ROOT/bin/cuore-update"
first_use=$(grep -n 'CUORE_PATH\|cuore-' "$script" | grep -v '^[0-9]*:#' | head -n 1)
# shellcheck disable=SC2016 # the script's own text, $ and all
[[ $first_use == *'export CUORE_PATH=${CUORE_PATH:-/usr/share/cuore}'* ]] ||
  fail "cuore update sets CUORE_PATH before its first step" "$first_use"

# The line itself: unset gets the default, set is kept.
line=$(grep -m1 '^export CUORE_PATH=' "$script")
got=$(env -u CUORE_PATH bash -c "$line; echo \$CUORE_PATH")
[[ $got == /usr/share/cuore ]] || fail "an unset CUORE_PATH becomes the packaged one" "$got"
got=$(CUORE_PATH=/home/me/cuore bash -c "$line; echo \$CUORE_PATH")
[[ $got == /home/me/cuore ]] || fail "a dev-linked CUORE_PATH is kept" "$got"

pass "cuore update sets CUORE_PATH when nothing else did"
