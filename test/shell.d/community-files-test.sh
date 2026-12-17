#!/bin/bash
# The community files (D142): the Code of Conduct is Contributor Covenant
# 2.1 with a real way to report, the guides point at files and commands that exist,
# and the GitHub forms are welcoming.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

for file in CODE_OF_CONDUCT.md CONTRIBUTING.md GOVERNANCE.md SECURITY.md \
  .github/pull_request_template.md .github/ISSUE_TEMPLATE/bug.yml; do
  [[ -s $ROOT/$file ]] || fail "$file exists"
done
pass "the community files exist"

coc="$ROOT/CODE_OF_CONDUCT.md"
grep -q 'Contributor Covenant\]\[homepage\], version 2.1' "$coc" || fail "the Code of Conduct is Contributor Covenant 2.1"
! grep -q 'INSERT' "$coc" || fail "the Code of Conduct has no placeholder left"
grep -q 'Report content' "$coc" || fail "the Code of Conduct says how to report"
pass "the Code of Conduct is Contributor Covenant 2.1 with a way to report"

# Every relative Markdown link in the guides points at a file in the repository.
missing=()
for file in CODE_OF_CONDUCT.md CONTRIBUTING.md GOVERNANCE.md README.md; do
  while IFS= read -r target; do
    target=${target%%#*}
    [[ -z $target || -e $ROOT/$target ]] || missing+=("$file: $target")
  done < <(grep -oE '\]\([^)]+\)' "$ROOT/$file" | sed -E 's/^\]\((.*)\)$/\1/' | grep -vE '^(https?:|mailto:|#)' || true)
done
((${#missing[@]} == 0)) || fail "every relative link resolves" "${missing[*]}"
pass "every relative link in the guides resolves"

# Commands the guides and forms tell people to run exist.
for command in cuore-debug cuore-version; do
  [[ -x $ROOT/bin/$command ]] || fail "$command exists"
done
[[ -x $ROOT/tools/upstream-pick ]] || fail "tools/upstream-pick exists"
! grep -rqF 'cuore --version' "$ROOT/SECURITY.md" "$ROOT/CONTRIBUTING.md" "$ROOT/.github" ||
  fail "no guide names cuore --version, which doesn't exist"
pass "the commands the guides name exist"

# The forms welcome people; upstream's wording turned them away.
if grep -rqiE 'NOT FOR SUPPORT|gift, not a product|bought from a vendor' "$ROOT/.github" "$ROOT/CONTRIBUTING.md"; then
  fail "the forms and guides are welcoming"
fi
pass "the forms and guides are welcoming"
