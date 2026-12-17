#!/bin/bash
# tools/upstream-review (D161), in a throwaway checkout with a made-up
# upstream: commits since reviewed= are listed, hardware fixes and migrations
# first, upstream's name is renamed, and a missing branch is an error.

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "${tmp:?}"' EXIT
failures=0
pass() { printf 'ok - %s\n' "$1"; }
fail() {
  printf 'not ok - %s\n' "$1" >&2
  failures=$((failures + 1))
}

up=omar""chy
git init -q "$tmp/repo"
cd "$tmp/repo"
mkdir tools
cp "$ROOT/tools/upstream-review" "$ROOT/tools/rebrand" tools/
commit() { # file subject
  mkdir -p "$(dirname "$1")"
  echo "$2" >>"$1"
  git add -A
  git -c user.name=t -c user.email=t@example.org commit -q -m "$2"
}
commit README start
reviewed=$(git rev-parse HEAD)
commit install/hardware/fix.sh "Fix the trackpad"
commit "bin/$up-hw-thing" "Detect the $up laptop"
commit migrations/1.sh "Add a migration"
commit README "Tidy the readme"
git update-ref refs/remotes/upstream/quattro HEAD
git reset -q --hard "$reviewed"
printf 'reviewed=%s\n' "$reviewed" >UPSTREAM

out=$(tools/upstream-review 2>&1) || fail "the review runs"
if grep -q '^Upstream has 4 new commit(s)' <<<"$out"; then pass "every new commit is counted"; else fail "every new commit is counted"; fi
important=$(sed -n '/^### Hardware/,/^### Everything/p' <<<"$out")
for subject in "Fix the trackpad" "Add a migration" "Detect the cuore laptop"; do
  grep -q "$subject" <<<"$important" || fail "hardware fixes and migrations come first ($subject)"
done
pass "hardware fixes and migrations come first"
if sed -n '/^### Everything/,$p' <<<"$out" | grep -q "Tidy the readme"; then pass "the rest is listed after"; else fail "the rest is listed after"; fi
if ! grep -qi "$up" <<<"$out"; then pass "upstream's name is renamed"; else fail "upstream's name is renamed"; fi
if ! tools/upstream-review upstream/missing >/dev/null 2>&1; then pass "a branch that isn't fetched is an error"; else fail "a branch that isn't fetched is an error"; fi

((failures == 0)) || exit 1
