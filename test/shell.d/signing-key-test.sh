#!/bin/bash
# Literal $ text is compared and written on purpose throughout this file.
# shellcheck disable=SC2016

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
mkdir -p "$TMPDIR/bin"

key=$(tr -d '[:space:]' <"$ROOT/default/pacman/signing-key")
[[ $key =~ ^[0-9A-F]{40}$ ]] || fail "default/pacman/signing-key holds one full fingerprint" "$key"
pass "default/pacman/signing-key holds one full fingerprint"

# Upstream's packaging key must never be trusted by an Cuore system.
upstream_key=40DFB630FF42BCFFB047046CF0134EE680CAC571
hits=$(grep -rn "$upstream_key" "$ROOT/bin" "$ROOT/install" "$ROOT/migrations" "$ROOT/default" "$ROOT/shell" || true)
[[ -z $hits ]] || fail "upstream's packaging key appears nowhere" "$hits"
pass "upstream's packaging key appears nowhere"

# Fakes record what would be trusted; nothing touches the real keyring.
printf '#!/bin/bash\necho "$*" >>"%s/calls"\n[[ $1 == --list-keys ]] && exit 1\nexit 0\n' "$TMPDIR" >"$TMPDIR/bin/pacman-key"
printf '#!/bin/bash\n"$@"\n' >"$TMPDIR/bin/sudo"
printf '#!/bin/bash\nexit 0\n' >"$TMPDIR/bin/pacman"
printf '#!/bin/bash\nexit 0\n' >"$TMPDIR/bin/cuore-pkg-missing"
printf '#!/bin/bash\nexit 0\n' >"$TMPDIR/bin/cuore-pkg-add"
chmod +x "$TMPDIR/bin/"*

PATH="$TMPDIR/bin:$PATH" CUORE_PATH="$ROOT" "$ROOT/bin/cuore-update-keyring" >/dev/null 2>&1
grep -qx -- "--lsign-key $key" "$TMPDIR/calls" || fail "update-keyring trusts the key in signing-key" "$(cat "$TMPDIR/calls")"
pass "update-keyring trusts the key in signing-key"

# The key ships with Cuore (signing-key.asc), so trusting it asks no keyserver: the
# network audit (docs/network.md) lists no keyserver, and PRINCIPLES 4 allows none.
grep -qx -- "--add $ROOT/default/pacman/signing-key.asc" "$TMPDIR/calls" ||
  fail "update-keyring adds the shipped signing-key.asc" "$(cat "$TMPDIR/calls")"
pass "update-keyring adds the shipped signing-key.asc"
if grep -qE -- '--recv-keys|--keyserver|--refresh-keys' "$TMPDIR/calls"; then
  fail "update-keyring asks no keyserver" "$(cat "$TMPDIR/calls")"
fi
pass "update-keyring asks no keyserver"

printf 'not-a-fingerprint\n' >"$TMPDIR/bad-key"
if PATH="$TMPDIR/bin:$PATH" CUORE_PATH="$ROOT" CUORE_SIGNING_KEY_FILE="$TMPDIR/bad-key" \
  "$ROOT/bin/cuore-update-keyring" >/dev/null 2>&1; then
  fail "update-keyring refuses a malformed fingerprint"
fi
pass "update-keyring refuses a malformed fingerprint"

# The public key ships next to its fingerprint, so a plain Arch install can trust it
# without downloading it from the repository it is meant to verify (install.sh).
if command -v gpg >/dev/null; then
  gnupg=$(mktemp -d)
  GNUPGHOME=$gnupg gpg --batch --quiet --import "$ROOT/default/pacman/signing-key.asc" 2>/dev/null
  shipped=$(GNUPGHOME=$gnupg gpg --batch --with-colons --list-keys 2>/dev/null | awk -F: '/^fpr/ {print $10; exit}')
  rm -rf "$gnupg"
  [[ $shipped == "$key" ]] || fail "signing-key.asc is the key named in signing-key" "$shipped"
  pass "signing-key.asc is the key named in signing-key"
fi

# SECURITY.md shows the same key people are told to check against (D165).
shown=$(grep -oE '^([0-9A-F]{4} ){5} ([0-9A-F]{4} ?){5}$' "$ROOT/SECURITY.md" | tr -d ' ' || true)
[[ $shown == "$(tr -d '[:space:]' <"$ROOT/default/pacman/signing-key")" ]] ||
  fail "SECURITY.md shows the shipped signing key" "SECURITY.md: ${shown:-none}"
pass "SECURITY.md shows the shipped signing key"
