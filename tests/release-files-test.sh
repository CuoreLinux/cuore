#!/bin/bash
# Versions (D160): `version` names the release being worked towards as X.Y.Z
# (cuore-pkgs' bin/pkgver builds from it), CHANGELOG.md has a section for it,
# and the update prompt's "What's new" link points at the changelog.

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
failures=0
pass() { printf 'ok - %s\n' "$1"; }
fail() {
  printf 'not ok - %s\n' "$1" >&2
  failures=$((failures + 1))
}

version=$(tr -d '[:space:]' <"$ROOT/version")
if [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then pass "version holds X.Y.Z"; else fail "version holds X.Y.Z (got '$version')"; fi

if grep -qE "^## ${version//./\\.}( |$)" "$ROOT/CHANGELOG.md"; then
  pass "CHANGELOG.md has a section for $version"
else fail "CHANGELOG.md has a section for $version"; fi

newest=$(grep -m1 -oE '^## [0-9]+\.[0-9]+\.[0-9]+' "$ROOT/CHANGELOG.md" | cut -c4-)
if [[ $newest == "$version" ]]; then pass "the newest changelog section is the version"; else fail "the newest changelog section is the version (got $newest)"; fi

if grep -q 'CuoreLinux/cuore/blob/distro/CHANGELOG.md' "$ROOT/bin/cuore-update-confirm"; then
  pass "the update prompt links to the changelog"
else fail "the update prompt links to the changelog"; fi

((failures == 0)) || exit 1
