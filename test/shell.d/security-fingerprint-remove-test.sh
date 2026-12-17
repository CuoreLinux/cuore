#!/bin/bash
# Removing fingerprint sign-in deletes the prints from the reader itself and
# from disk (D189, upstream 0d8edf381 and 93f566d25). The command runs with a
# PATH of fakes and a few basic tools, so nothing real is removed.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
log="$tmp/log"
for tool in bash grep sed tail cat; do ln -s "$(command -v "$tool")" "$tmp/bin/$tool"; done
cat >"$tmp/bin/sudo" <<SH
#!/bin/bash
echo "sudo \$*" >>"$log"
[[ \$1 == fprintd-delete ]] || exit 0
[[ -e "$tmp/no-reader" ]] && { echo "No devices available"; exit 1; }
exit 0
SH
printf '#!/bin/bash\n[[ -e "%s/has-fprintd" ]]\n' "$tmp" >"$tmp/bin/cuore-cmd-present"
printf '#!/bin/bash\necho "pkg-drop $*" >>"%s"\n' "$log" >"$tmp/bin/cuore-pkg-drop"
chmod +x "$tmp/bin/sudo" "$tmp/bin/cuore-cmd-present" "$tmp/bin/cuore-pkg-drop"
remove() { : >"$log"; PATH="$tmp/bin" "$ROOT/bin/cuore-remove-security-fingerprint" 2>&1; }
me=$(id -un)

touch "$tmp/has-fprintd"
remove >/dev/null || fail "removal succeeds with a reader"
grep -qx "sudo fprintd-delete $me" "$log" || fail "the reader's own copy of the prints is deleted" "$(cat "$log")"
grep -qx "sudo rm -rf -- /var/lib/fprint/$me" "$log" || fail "the saved prints are deleted from disk" "$(cat "$log")"
[[ $(grep -n 'fprintd-delete\|pkg-drop' "$log" | head -1) == *fprintd-delete* ]] || fail "the reader is cleared while fprintd is still installed"

touch "$tmp/no-reader"
output=$(remove) || fail "removal goes on without a reader"
grep -q "No fingerprint reader is available now" <<<"$output" || fail "a missing reader is said plainly" "$output"
grep -q '^pkg-drop fprintd' "$log" || fail "the packages still go when the reader is missing"

rm "$tmp/has-fprintd"
remove >/dev/null || fail "removal succeeds without fprintd"
! grep -q 'fprintd-delete' "$log" || fail "nothing is asked of fprintd when it is not installed"

pass "removing fingerprint sign-in deletes the prints from the reader and the disk"

# Setup that could not verify the new print says so with its exit status too
# (upstream a1fa8cdc8).
grep -A1 'Verification failed' "$ROOT/bin/cuore-setup-security-fingerprint" | grep -qx '    exit 1' ||
  fail "a print that does not verify fails the setup"
grep -q 'apart from the few' "$ROOT/manual/48-security.md" || fail "the manual says what the firewall lets in"
pass "a print that does not verify fails the setup"
