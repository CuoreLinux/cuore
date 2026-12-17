#!/bin/bash
# Literal $ text is compared and written on purpose throughout this file.
# shellcheck disable=SC2016

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

channel_for() {
  CUORE_PACMAN_CONF="$TMPDIR/pacman.conf" "$ROOT/bin/cuore-version-channel"
}

for channel in stable rc edge; do
  cp "$ROOT/default/pacman/pacman-$channel.conf" "$TMPDIR/pacman.conf"
  [[ $(channel_for) == "$channel" ]] || fail "the shipped $channel pacman.conf reads as $channel" "$(channel_for)"
done
pass "each shipped pacman.conf reads as its own channel"

printf '[cuore]\nServer = https://example.com/$arch\n' >"$TMPDIR/pacman.conf"
[[ $(channel_for) == "unknown" ]] || fail "a foreign repository reads as unknown" "$(channel_for)"
pass "a foreign repository reads as unknown"

for channel in stable rc edge; do
  grep -qxF 'Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch' "$ROOT/default/pacman/mirrorlist-$channel" ||
    fail "the $channel mirrorlist uses Arch's official mirror"
done
pass "every channel uses Arch's official mirror"

if grep -rqiE 'omarchy\.org' "$ROOT/default/pacman" "$ROOT/bin" "$ROOT/install" "$ROOT/migrations"; then
  fail "no package source points at upstream's servers" "$(grep -rliE 'omarchy\.org' "$ROOT/default/pacman" "$ROOT/bin" "$ROOT/install" "$ROOT/migrations")"
fi
pass "no package source points at upstream's servers"

# Packages come from Arch's mirrors and Cuore's repository only; no third-party
# repository and no unsigned one (D61, D107).
others=$(grep -rnE '^[#[:space:]]*Server *= *https?://' "$ROOT/default/pacman" "$ROOT/bin" "$ROOT/install" "$ROOT/migrations" |
  grep -vE 'Server = https://(geo\.mirror\.pkgbuild\.com/\$repo/os/\$arch|github\.com/CuoreLinux/cuore-pkgs/releases/download/)' || true)
[[ -z $others ]] || fail "packages come only from Arch's mirrors and Cuore's repository" "$others"
unsigned=$(grep -rnE 'SigLevel *= *Never' "$ROOT/default/pacman" "$ROOT/bin" "$ROOT/install" "$ROOT/migrations" || true)
[[ -z $unsigned ]] || fail "no repository skips signature checks" "$unsigned"
pass "packages come only from Arch's mirrors and Cuore's signed repository"
