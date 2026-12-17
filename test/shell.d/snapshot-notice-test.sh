#!/bin/bash
# After booting a snapshot, a notice offers to restore it (D151): login runs
# cuore-snapshot-notice, which speaks only on a snapshot boot, waits for the
# notification service, and opens cuore-snapshot restore on a click.
# limine-snapper-sync's own notice, which starts too early, is hidden.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
calls="$tmp/calls"
for command in cuore-notification-wait cuore-notification-send; do
  printf '#!/bin/bash\necho "%s $*" >>"%s"\n' "$command" "$calls" >"$tmp/bin/$command"
done
chmod +x "$tmp/bin/"*

notice() { # cmdline
  printf '%s\n' "$1" >"$tmp/cmdline"
  : >"$calls"
  CUORE_CMDLINE="$tmp/cmdline" PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-snapshot-notice"
}

notice "cryptdevice=PARTUUID=x:root root=/dev/mapper/root rootflags=subvol=@ rw rootfstype=btrfs"
[[ ! -s $calls ]] || fail "a normal boot shows no notice" "$(cat "$calls")"
pass "a normal boot shows no notice"

notice "root=/dev/mapper/root rootflags=subvol=/@/.snapshots/12/snapshot rw rootfstype=btrfs"
[[ $(head -n 1 "$calls") == "cuore-notification-wait "* ]] || fail "the notice waits for the notification service" "$(cat "$calls")"
grep -q '^cuore-notification-send .*Running snapshot 12 .*--exec cuore-launch-floating-terminal-with-presentation cuore-snapshot restore$' "$calls" ||
  fail "a snapshot boot names the snapshot and restores it on a click" "$(cat "$calls")"
pass "a snapshot boot shows a notice that restores it on a click"

grep -qF 'hl.exec_cmd(o.launch("cuore-snapshot-notice"))' "$ROOT/default/hypr/autostart.lua" ||
  fail "login runs the snapshot notice"
grep -qx 'Hidden=true' "$ROOT/config/autostart/limine-restore-notify.desktop" ||
  fail "limine-snapper-sync's own notice is hidden"
grep -q 'click the' "$ROOT/docs/rollback.md" || fail "docs/rollback.md describes the notice"
pass "login runs the notice, and the package's own is hidden"
