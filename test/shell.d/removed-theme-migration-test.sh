#!/bin/bash
# An update that removes the theme a system is on moves it to the
# Cuore theme and says so; a theme of the same name the user owns stays.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
migration="$ROOT/migrations/1797259437.sh"
mkdir -p "$tmp/bin"
# shellcheck disable=SC2016 # the fakes' own text
printf '%s\n' '#!/bin/bash' 'echo "set $*" >>"$CALLS"; echo "$1" >"$HOME/.local/state/cuore/current/theme.name"' >"$tmp/bin/cuore-theme-set"
# shellcheck disable=SC2016
printf '%s\n' '#!/bin/bash' 'echo "notify $*" >>"$CALLS"' >"$tmp/bin/cuore-notification-send"
chmod +x "$tmp/bin"/*

run_on() { # theme name, optional "own" for a user copy of it
  home="$tmp/home-$RANDOM"
  mkdir -p "$home/.local/state/cuore/current"
  [[ -z $1 ]] || echo "$1" >"$home/.local/state/cuore/current/theme.name"
  [[ ${2:-} != own ]] || mkdir -p "$home/.config/cuore/themes/$1"
  : >"$tmp/calls"
  HOME="$home" CALLS="$tmp/calls" PATH="$tmp/bin:$PATH" bash -euo pipefail "$migration" >/dev/null
}

run_on miasma
grep -qx 'set cuore' "$tmp/calls" || fail "a system on a removed theme moves to Cuore" "$(cat "$tmp/calls")"
grep -q 'notify .*no longer ships the miasma theme' "$tmp/calls" || fail "the user is told which theme went away"
pass "a removed theme is replaced by Cuore, with a notice"

HOME="$home" CALLS="$tmp/calls" PATH="$tmp/bin:$PATH" bash -euo pipefail "$migration" >/dev/null
[[ $(grep -c '^set ' "$tmp/calls") == 1 ]] || fail "the migration is idempotent"
pass "running it again changes nothing"

for kept in cuore notte high-contrast-light; do
  run_on "$kept"
  [[ ! -s $tmp/calls ]] || fail "a system on $kept is left alone" "$(cat "$tmp/calls")"
done
pass "a system on a theme that still ships is left alone"

run_on nord own
[[ ! -s $tmp/calls ]] || fail "a theme of a removed name that the user owns stays" "$(cat "$tmp/calls")"
pass "the user's own theme of the same name stays"

run_on ""
[[ ! -s $tmp/calls ]] || fail "a system with no theme recorded is left alone"
pass "no theme recorded, nothing done"

# The migration's list is exactly what left themes/, and nothing that ships.
listed=$(sed -n 's/^removed="\(.*\)"$/\1/p' "$migration" | tr ' ' '\n' | sort)
[[ $(wc -l <<<"$listed") == 25 ]] || fail "the migration names the 25 removed themes"
for name in $listed; do
  [[ ! -d $ROOT/themes/$name ]] || fail "$name is listed as removed but still ships"
done
pass "the migration names what was removed"
