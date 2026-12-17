#!/bin/bash
# Literal $ text is written into fake commands on purpose.
# shellcheck disable=SC2016

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

# Nothing reaches the network unless the user started it or switched it on (D82).
shipped=$(jq -r '[.bar.layout[][] | if type == "object" then .id else . end] | join(" ")' "$ROOT/config/cuore/shell.json")
[[ " $shipped " != *" cuore.weather "* ]] || fail "the shipped bar has no weather (it looks up the location by IP)"
[[ " $shipped " != *" cuore.agents "* ]] || fail "the shipped bar has no AI usage widget"
pass "the shipped bar has no widget that goes online by itself"

grep -qF 'command: ["cuore-update-available", "--auto"]' "$ROOT/shell/plugins/bar/widgets/SystemUpdate.qml" ||
  fail "the bar's periodic update check marks itself automatic"
pass "the bar's periodic update check marks itself automatic"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home"
printf '#!/bin/bash\necho checked >>"%s/checkupdates"\n' "$tmp" >"$tmp/bin/checkupdates"
printf '#!/bin/bash\n[[ $1 == -Qq && $2 == cuore ]]\n' >"$tmp/bin/pacman"
chmod +x "$tmp/bin/"*
check() { HOME="$tmp/home" CUORE_PATH=/usr/share/cuore PATH="$tmp/bin:$ROOT/bin:$PATH" "$ROOT/bin/cuore-update-available" "$@" >/dev/null 2>&1 || true; }

check --auto
[[ ! -e $tmp/checkupdates ]] || fail "an automatic check stays offline until the user switches it on"
pass "an automatic check stays offline until the user switches it on"

check
[[ -e $tmp/checkupdates ]] || fail "a check the user starts runs"
pass "a check the user starts runs"

rm -f "$tmp/checkupdates"
HOME="$tmp/home" PATH="$tmp/bin:$ROOT/bin:$PATH" "$ROOT/bin/cuore-toggle" update-check on
check --auto
[[ -e $tmp/checkupdates ]] || fail "automatic checks run once switched on"
pass "automatic checks run once switched on"
