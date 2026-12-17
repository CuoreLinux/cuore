#!/bin/bash
# Fixes from the November 2026 security audit (D189).

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

# NetworkManager's stock connectivity check pings a server; Cuore pings nothing.
conf="$ROOT/etc/NetworkManager/conf.d/cuore-no-connectivity-check.conf"
[[ $(grep -v '^#' "$conf") == $'[connectivity]\nenabled=false' ]] || fail "the connectivity check is switched off"
grep -q 'Pinging anything to see whether the network is up' "$ROOT/docs/network.md" ||
  fail "docs/network.md still promises no ping"
pass "NetworkManager's connectivity check is off"

# The installer's passwordless grant for extras cannot outlive the first boot.
tmpfiles="$ROOT/etc/tmpfiles.d/cuore-install-extras-sudo.conf"
grep -qx 'r! /etc/sudoers.d/zz-cuore-install-extras' "$tmpfiles" ||
  fail "the first boot removes a leftover installer grant"
iso="$ROOT/../cuore-iso/configs/airootfs/usr/share/cuore-iso/orchestrator/phases_impl.py"
if [[ -f $iso ]]; then
  grep -q 'zz-cuore-install-extras' "$iso" || fail "the installer still writes the grant under the name the first boot removes"
fi
pass "a leftover installer grant is removed at boot"

# The update's transcript is the user's own file, not a fixed name in /tmp that
# another account could create first (D191).
# shellcheck disable=SC2016 # the text searched for is literal
grep -q 'update_log="${XDG_STATE_HOME:-$HOME/.local/state}/cuore/update.log"' "$ROOT/bin/cuore-update" ||
  fail "the update logs to the user's state folder"
! grep -rq '/tmp/cuore-update\.log' "$ROOT/bin" "$ROOT/docs/update-process.md" || fail "nothing reads the old log path"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
XDG_STATE_HOME="$tmp" "$ROOT/bin/cuore-update-analyze-logs" || fail "a missing log is nothing to analyse"
mkdir -p "$tmp/cuore"
printf 'Updating linux initcpios\n' >"$tmp/cuore/update.log"
XDG_STATE_HOME="$tmp" "$ROOT/bin/cuore-update-analyze-logs" | grep -q 'Initramfs generation may have failed' ||
  fail "the analyser reads the log where the update writes it"
pass "the update log lives in the user's state folder"

# Rust and OCaml come from Arch's signed packages, not installers run from the
# network (SECURITY.md).
! grep -qE 'curl[^|]*\|[[:space:]]*(ba)?sh|bash -c "\$\(curl' "$ROOT/bin/cuore-install-dev-env" ||
  fail "no developer tool is installed by a script from the network"
grep -q 'cuore-pkg-add rustup' "$ROOT/bin/cuore-install-dev-env" || fail "Rust comes from the rustup package"
grep -q 'cuore-pkg-add opam' "$ROOT/bin/cuore-install-dev-env" || fail "OCaml comes from the opam package"
pass "developer tools are not installed by scripts from the network"
