#!/bin/bash
# Tests for install.sh in --dry-run mode, with fake disk tools. Changes nothing.

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
failures=0

check() {
  local description=$1 expected=$2 actual=$3
  if [[ $actual == *"$expected"* ]]; then
    printf 'ok - %s\n' "$description"
  else
    printf 'not ok - %s\n  expected to contain: %s\n  actual:\n%s\n' "$description" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

refute() {
  local description=$1 unexpected=$2 actual=$3
  if [[ $actual != *"$unexpected"* ]]; then
    printf 'ok - %s\n' "$description"
  else
    printf 'not ok - %s\n  should not contain: %s\n' "$description" "$unexpected" >&2
    failures=$((failures + 1))
  fi
}

mkdir -p "$TMP/bin"
printf 'ID=arch\n' >"$TMP/arch-release"
printf 'ID=omarchy\n' >"$TMP/other-release"

fake() { printf '#!/bin/bash\n%s\n' "$2" >"$TMP/bin/$1" && chmod +x "$TMP/bin/$1"; }

# An encrypted disk: btrfs @ inside LUKS on vda2.
encrypted_disk() {
  fake findmnt 'case "$*" in *SOURCE*) echo "/dev/mapper/root[/@]";; *FSTYPE*) echo btrfs;; *OPTIONS*) echo "rw,relatime,ssd,subvolid=256,subvol=/@";; esac'
  fake lsblk 'echo crypt'
  fake cryptsetup 'printf "  type:    LUKS2\n  device:  /dev/vda2\n"'
  fake blkid 'case "$*" in *vda2*) echo 11111111-2222-3333-4444-555555555555;; *) echo 99999999-aaaa-bbbb-cccc-dddddddddddd;; esac'
}

plain_disk() {
  fake findmnt 'case "$*" in *SOURCE*) echo "/dev/vda2[/@]";; *FSTYPE*) echo btrfs;; *OPTIONS*) echo "rw,subvol=/@";; esac'
  fake lsblk 'echo part'
  fake blkid 'echo 99999999-aaaa-bbbb-cccc-dddddddddddd'
}

install() {
  PATH="$TMP/bin:$PATH" CUORE_OS_RELEASE="$TMP/arch-release" "$ROOT/install.sh" --dry-run "$@" 2>&1
}

encrypted_disk
out=$(install --user alex --terminal foot)
check "encrypted: cmdline opens LUKS by UUID as cuore_root" \
  "cryptdevice=UUID=11111111-2222-3333-4444-555555555555:cuore_root root=/dev/mapper/cuore_root" "$out"
check "encrypted: root is the btrfs subvolume @" "rootflags=subvol=@ rw rootfstype=btrfs" "$out"
check "the kernel command line is written for the boot tools" "would write /etc/kernel/cmdline" "$out"
check "Cuore's Limine look is installed before the entries" "/usr/share/cuore/default/limine/limine.conf /boot/limine.conf" "$out"
check "encrypted: the initramfs crypttab names the LUKS UUID" \
  "cuore_root  UUID=11111111-2222-3333-4444-555555555555  none  luks,discard" "$out"
refute "encrypted: no auto-login, the login screen still shows" "[Autologin]" "$out"
check "the login screen logs in the installed user" $'/var/lib/sddm/state.conf:\n[Last]\nSession=cuore.desktop\nUser=alex' "$out"
check "the shipped key is trusted, not one fetched from the network" "pacman-key --add $ROOT/default/pacman/signing-key.asc" "$out"
check "the chosen terminal is installed" " foot" "$out"
check "the system base is installed" "quickshell" "$out"
order=no
[[ $out == *"pacman -Sy --noconfirm --needed archlinux-keyring"*"pacman -Su --noconfirm"*"pacman -S --noconfirm --needed cuore-keyring"* ]] && order=yes
check "the keyring, then a full upgrade, then Cuore: never a partial upgrade (D129)" "yes" "$order"
refute "no app from the chooser is installed" "chromium" "$out"
check "setup runs as the ISO does" "cuore-apply-system --install-user alex --first-install" "$out"
check "user setup runs as the user" "runuser -u alex" "$out"
check "user setup gets the user's home" "HOME=" "$out"
check "the user's home gets Cuore's defaults without overwriting" "cp -a --update=none /etc/skel/." "$out"
check "setup logs to the console too" "CUORE_LOG_TO_STDOUT=1" "$out"
check "the default repository is Cuore's" "cuore-pkgs/releases/download/stable-" "$out"

# A development repository is signed with the development key, which only an
# explicit --trust-key adds, after Cuore's own key (D134).
out=$(install --user alex --terminal foot)
check "Cuore's release key is trusted" "would run: pacman-key --lsign-key 5C76BE373746DACB4B4A40EDDD708E3A1E288C7D" "$out"
refute "no other key is trusted unless asked" "--trust-key" "$out"
check "only one key is trusted by default" "1" "$(grep -c 'pacman-key --lsign-key' <<<"$out")"
cp "$ROOT/../cuore-pkgs/dev/signing-key.asc" "$TMP/dev.asc" 2>/dev/null ||
  cp "$ROOT/default/pacman/signing-key.asc" "$TMP/dev.asc"
dev_fpr=$(gpg --homedir "$(mktemp -d)" --show-keys --with-colons "$TMP/dev.asc" 2>/dev/null | awk -F: '/^fpr/ { print $10; exit }')
out=$(install --user alex --terminal foot --repo 'http://10.0.2.2:8080' --trust-key "$TMP/dev.asc")
check "--trust-key adds that key too" "would run: pacman-key --add $TMP/dev.asc" "$out"
check "--trust-key trusts it by its own fingerprint" "would run: pacman-key --lsign-key $dev_fpr" "$out"
order=no
[[ $out == *"--lsign-key 5C76BE373746DACB4B4A40EDDD708E3A1E288C7D"*"--add $TMP/dev.asc"* ]] && order=yes
check "after Cuore's own key" "yes" "$order"
status=0
install --user alex --terminal foot --trust-key "$TMP/missing.asc" >/dev/null || status=$?
check "a missing key file is refused" "2" "$status"

out=$(install --user alex --terminal kitty --repo 'http://10.0.2.2:8080')
check "a repository can be given" "Server = http://10.0.2.2:8080" "$out"
check "a given repository survives setup's pacman.conf" "sed -i /^\[cuore\]/,/^\[/ s|^Server = .*|Server = http://10.0.2.2:8080| /etc/pacman.conf" "$out"
refute "the default repository needs no rewrite" "s|^Server = .*|Server = https://github.com" "$(install --user alex --terminal foot)"

# The extras (D92): none unless chosen; picked on screen or from a file, then
# installed as the user with sudo allowed only for that step.
refute "no extras unless chosen" "cuore-choose" "$out"
refute "no password-free sudo unless extras are chosen" "NOPASSWD" "$out"
printf 'zed\neditor zed\n' >"$TMP/choices"
out=$(install --user alex --terminal foot --choices "$TMP/choices")
check "a choices file is copied where the user can read it" "install -m 644 $TMP/choices /var/tmp/cuore-choices" "$out"
check "the extras install as the user through cuore choose" "runuser -u alex -- env" "$out"
check "the extras install from the choices" "cuore-choose --from /var/tmp/cuore-choices --yes" "$out"
check "the system is fully updated before the extras, never a partial upgrade (D129)" "would run: pacman -Syu --noconfirm" "$out"
order=no
[[ $out == *"pacman -Syu --noconfirm"*"cuore-choose --from"* ]] && order=yes
check "the update comes before the extras" "yes" "$order"
check "sudo works without a password only for that step" "alex ALL=(ALL:ALL) NOPASSWD: ALL" "$out"
removal=no
[[ $out == *"cuore-choose --from"*"rm -f /etc/sudoers.d/zz-cuore-install-extras"* ]] && removal=yes
check "the permission is removed right after" "yes" "$removal"
on_exit=no
grep -q "trap 'rm -f /etc/sudoers.d/zz-cuore-install-extras' EXIT" "$ROOT/install.sh" && on_exit=yes
check "the permission is removed on any exit" "yes" "$on_exit"
# The last matching sudoers rule wins, so the permission must sort after the
# files that require a password (D95).
last=$(printf '%s\n' wheel 00-cuore-wheel 99-cuore-nopasswd-alex cuore-dns cuore-dev-path zz-cuore-install-extras | LC_ALL=C sort | tail -1)
check "the permission sorts after every other sudoers file" "zz-cuore-install-extras" "$last"
out=$(install --user alex --terminal foot --choose)
check "--choose shows the chooser to the user during the install" "cuore-choose --pick-only /var/tmp/cuore-choices" "$out"
set +e
install --user alex --terminal foot --choices "$TMP/missing" >/dev/null 2>&1
status=$?
set -e
check "a missing choices file is refused" "1" "$status"

plain_disk
out=$(install --user alex --terminal ghostty)
check "plain: cmdline uses the btrfs UUID" "root=UUID=99999999-aaaa-bbbb-cccc-dddddddddddd" "$out"
refute "plain: no auto-login" "[Autologin]" "$out"
refute "plain: no crypttab" "crypttab" "$out"

set +e
PATH="$TMP/bin:$PATH" CUORE_OS_RELEASE="$TMP/arch-release" "$ROOT/install.sh" --dry-run --user alex >/dev/null 2>&1
status=$?
set -e
check "no terminal picked is a usage error" "2" "$status"

set +e
out=$(PATH="$TMP/bin:$PATH" CUORE_OS_RELEASE="$TMP/other-release" "$ROOT/install.sh" --dry-run --user alex --terminal foot 2>&1)
status=$?
set -e
check "a system that isn't plain Arch is refused" "1" "$status"
check "the refusal says why" "isn't a plain Arch Linux system" "$out"

fake findmnt 'case "$*" in *SOURCE*) echo "/dev/vda2";; *FSTYPE*) echo ext4;; *OPTIONS*) echo rw;; esac'
set +e
install --user alex --terminal foot >/dev/null
status=$?
set -e
check "a root that isn't btrfs is refused" "1" "$status"

# Theme and sizes (D147): Cuore, 12 and 24 unless asked, written for the user.
encrypted_disk
out=$(install --user alex --terminal foot)
check "the default look is Cuore at the default sizes" $'install-look:\ntheme=cuore\ntext_size=12\npointer_size=24' "$out"
check "the look file is the user's" "chown alex: " "$out"
out=$(install --user alex --terminal foot --theme laguna --text-size 16 --pointer-size 32)
check "the chosen theme and sizes are written" $'install-look:\ntheme=laguna\ntext_size=16\npointer_size=32' "$out"
for bad in "--theme nope" "--theme ../cuore" "--text-size 13" "--pointer-size 30"; do
  set +e
  # Word splitting into an option and its value is the point here.
  # shellcheck disable=SC2086
  install --user alex --terminal foot $bad >/dev/null
  status=$?
  set -e
  check "install.sh refuses $bad (exit 2)" "2" "$status"
done

if ((failures > 0)); then
  printf '%d install test(s) failed\n' "$failures" >&2
  exit 1
fi
echo "all install tests passed"
