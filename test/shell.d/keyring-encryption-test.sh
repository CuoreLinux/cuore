#!/bin/bash
# The keyring of saved passwords has no password only where the disk itself is
# encrypted (D191). Each install script runs both ways, with a faked
# cuore-disk-encrypted and throwaway copies of the files it edits.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
printf '#!/bin/bash\n[[ -e "%s/encrypted" ]]\n' "$tmp" >"$tmp/bin/cuore-disk-encrypted"
chmod +x "$tmp/bin/cuore-disk-encrypted"

# The user step, in a throwaway HOME.
keyring_step() {
  rm -rf "${tmp:?}/home"
  mkdir -p "$tmp/home"
  HOME="$tmp/home" PATH="$tmp/bin:$PATH" bash -euo pipefail "$ROOT/install/user/default-keyring.sh"
}
keyring="$tmp/home/.local/share/keyrings/Default_keyring.keyring"

touch "$tmp/encrypted"
keyring_step
[[ -f $keyring && $(stat -c %a "$keyring") == 600 ]] || fail "an encrypted disk gets the keyring without a password"
grep -qx 'Default_keyring' "$tmp/home/.local/share/keyrings/default" || fail "that keyring is the default"

rm "$tmp/encrypted"
keyring_step
[[ ! -e $tmp/home/.local/share/keyrings ]] || fail "a disk that isn't encrypted gets no keyring without a password"
pass "the keyring has no password only on an encrypted disk"

# The login step edits /etc/pam.d; here it edits copies.
stock_sddm=$'auth        include     system-login\n-auth       optional    pam_gnome_keyring.so\n-password   optional    pam_gnome_keyring.so    use_authtok\n-session    optional    pam_gnome_keyring.so    auto_start'
stock_passwd=$'auth\t\tinclude\t\tsystem-auth\npassword\tinclude\t\tsystem-auth'
login_step() {
  mkdir -p "$tmp/pam.d"
  printf '%s\n' "$stock_sddm" >"$tmp/pam.d/sddm"
  printf '%s\n' "$stock_passwd" >"$tmp/pam.d/passwd"
  PATH="$tmp/bin:$PATH" bash -euo pipefail <(sed "s|/etc/pam.d|$tmp/pam.d|g" "$ROOT/install/login/sddm.sh")
}

touch "$tmp/encrypted"
login_step
! grep -qE '^-(auth|password).*pam_gnome_keyring' "$tmp/pam.d/sddm" || fail "an encrypted disk's login creates no second keyring"
grep -q '^-session.*pam_gnome_keyring' "$tmp/pam.d/sddm" || fail "the keyring daemon still starts at login"
! grep -q 'pam_gnome_keyring' "$tmp/pam.d/passwd" || fail "passwd is left alone on an encrypted disk"

rm "$tmp/encrypted"
login_step
[[ $(cat "$tmp/pam.d/sddm") == "$stock_sddm" ]] || fail "without encryption the login unlocks the keyring with the password"
grep -qx $'password\toptional\tpam_gnome_keyring.so' "$tmp/pam.d/passwd" || fail "a password change reaches the keyring"
PATH="$tmp/bin:$PATH" bash -euo pipefail <(sed "s|/etc/pam.d|$tmp/pam.d|g" "$ROOT/install/login/sddm.sh")
[[ $(grep -c 'pam_gnome_keyring' "$tmp/pam.d/passwd") == 1 ]] || fail "running the login step twice adds the line once"
pass "without disk encryption the keyring is locked with the account password"

# The detector reads the root filesystem's own device stack.
mkdir -p "$tmp/fake"
printf '#!/bin/bash\necho "${FAKE_SOURCE:-}"\n' >"$tmp/fake/findmnt"
printf '#!/bin/bash\n[[ ${*: -1} == /dev/mapper/root || ${*: -1} == /dev/sda2 ]] || exit 1\nprintf "%%s\\n" $FAKE_TYPES\n' >"$tmp/fake/lsblk"
chmod +x "$tmp/fake/findmnt" "$tmp/fake/lsblk"
detect() { PATH="$tmp/fake:$PATH" "$ROOT/bin/cuore-disk-encrypted"; }
FAKE_SOURCE='/dev/mapper/root[/@]' FAKE_TYPES="crypt part disk" detect || fail "a root on dm-crypt is encrypted"
! FAKE_SOURCE='/dev/sda2[/@]' FAKE_TYPES="part disk" detect || fail "a plain partition is not encrypted"
! FAKE_SOURCE='' FAKE_TYPES="crypt" detect || fail "an unreadable root counts as not encrypted"
pass "cuore-disk-encrypted reads the root filesystem's device stack"
