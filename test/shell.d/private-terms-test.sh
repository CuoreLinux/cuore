#!/bin/bash
# tools/private-terms: a tracked file with a private term fails the check, the
# report never repeats the term, and without a list the check is skipped. And
# the list is not in this repository.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
repo="$tmp/repo"
mkdir -p "$repo/tools" "$tmp/home"
cp "$ROOT/tools/private-terms" "$repo/tools/"
git -C "$repo" init -q
printf '%s\n' 'a harmless line' 'the screen is a Dell ZZ99SERIAL77' >"$repo/notes.txt"
printf '%s\n' 'nothing here' >"$repo/clean.txt"
printf '%s\n' 'ZZ99SERIAL77 in a file git does not track' >"$repo/untracked.txt"
git -C "$repo" add notes.txt clean.txt tools

check() {
  (cd "$repo" && env -u CUORE_PRIVATE_TERMS -u CUORE_PRIVATE_TERMS_LIST HOME="$tmp/home" "$@" tools/private-terms 2>&1)
}

out=$(check) || fail "without a list the check is skipped" "$out"
[[ $out == *skipped* ]] || fail "without a list the check is skipped" "$out"
pass "without a list the check is skipped"

printf '%s\n' '# what must not be published' '' 'someone@example.org' 'zz99serial77' >"$tmp/terms"
if out=$(check env CUORE_PRIVATE_TERMS="$tmp/terms"); then
  fail "a tracked file with a private term fails" "$out"
fi
[[ $out == *"private term 2 in notes.txt:2"* ]] || fail "the place is reported as file and line" "$out"
[[ $out != *untracked.txt* ]] || fail "only tracked files are read" "$out"

# A keyring or an image holds text too: binary files are read as well.
printf 'key\000ring someone@example.org\000\001' >"$repo/keys.bin"
git -C "$repo" add keys.bin
out=$(check env CUORE_PRIVATE_TERMS="$tmp/terms") || true
[[ $out == *"private term 1 in keys.bin:"* ]] || fail "binary files are read as well" "$out"
git -C "$repo" rm -q --cached keys.bin
rm "$repo/keys.bin"
pass "a tracked file with a private term fails, whatever its case"

[[ ${out,,} != *zz99serial77* && $out != *Dell* ]] || fail "the report repeats neither the term nor the line" "$out"
pass "the report repeats neither the term nor the line"

if out=$(check env CUORE_PRIVATE_TERMS_LIST=$'someone@example.org\nZZ99SERIAL77'); then
  fail "the list can come from the environment" "$out"
fi
pass "the list can come from the environment, for a CI secret"

printf '%s\n' 'someone@example.org' >"$tmp/terms"
out=$(check env CUORE_PRIVATE_TERMS="$tmp/terms") || fail "a list with no match passes" "$out"
pass "a list with no match passes"

# The list lives outside the repository: nothing tracked is called like it.
others=$(git -C "$ROOT" ls-files | grep -i 'private-terms' | grep -v -x -e 'tools/private-terms' -e 'test/shell.d/private-terms-test.sh' || true)
[[ -z $others ]] || fail "no list of private terms is tracked" "$others"
pass "no list of private terms is tracked"
