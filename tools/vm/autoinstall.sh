#!/bin/bash
# Runs inside the Arch Linux live ISO, in the test VM only (tools/vm/install).
# Makes a minimal encrypted Arch install on /dev/vda, then installs Cuore on it
# with install.sh, exactly as a person would after archinstall:
#
#   ESP (1 GiB, FAT32) at /boot, LUKS2 holding btrfs with @, @home, @log, @pkg;
#   base, linux, firmware, Limine, NetworkManager, sudo; one user in wheel.
#
# Settings come from $SERVER/vm.env (user, passwords, terminal, extras); the Cuore
# checkout from $SERVER/cuore.tar; packages from $SERVER/repo. Everything is
# logged to the serial console, which the host records.

set -euo pipefail
exec > >(tee -a /dev/ttyS0) 2>&1

SERVER=$(sed -nE 's/.*script=(http:\/\/[^/ ]+)\/.*/\1/p' /proc/cmdline)
DISK=/dev/vda

step() { printf '\n=== %s ===\n' "$*"; }
trap 'echo "CUORE-AUTOINSTALL-FAILED at line $LINENO"; sync; poweroff' ERR

step "Settings from $SERVER"
curl -fsS "$SERVER/vm.env" -o /root/vm.env
# shellcheck disable=SC1091
source /root/vm.env
: "${VM_USER:?}" "${VM_PASSWORD:?}" "${VM_LUKS_PASSWORD:?}" "${VM_TERMINAL:?}"

step "Partitions, LUKS and btrfs on $DISK"
sgdisk --zap-all "$DISK"
sgdisk -n1:0:+1G -t1:ef00 -c1:ESP -n2:0:0 -t2:8309 -c2:cryptroot "$DISK"
partprobe "$DISK"
mkfs.fat -F32 -n ESP "${DISK}1"
printf '%s' "$VM_LUKS_PASSWORD" | cryptsetup luksFormat --type luks2 --batch-mode "${DISK}2" -
printf '%s' "$VM_LUKS_PASSWORD" | cryptsetup open "${DISK}2" root -
mkfs.btrfs -f -L root /dev/mapper/root
mount /dev/mapper/root /mnt
for subvolume in @ @home @log @pkg; do btrfs subvolume create "/mnt/$subvolume"; done
umount /mnt
options=compress=zstd,noatime
mount -o "subvol=@,$options" /dev/mapper/root /mnt
mkdir -p /mnt/{boot,home,var/log,var/cache/pacman/pkg}
mount -o "subvol=@home,$options" /dev/mapper/root /mnt/home
mount -o "subvol=@log,$options" /dev/mapper/root /mnt/var/log
mount -o "subvol=@pkg,$options" /dev/mapper/root /mnt/var/cache/pacman/pkg
mount "${DISK}1" /mnt/boot

step "Plain Arch Linux"
pacstrap -K /mnt base linux linux-firmware btrfs-progs cryptsetup limine efibootmgr \
  networkmanager sudo
genfstab -U /mnt >>/mnt/etc/fstab
arch-chroot /mnt bash -euo pipefail -c "
  ln -sf /usr/share/zoneinfo/UTC /etc/localtime
  hwclock --systohc
  sed -i 's/^#en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen
  locale-gen
  echo LANG=en_US.UTF-8 >/etc/locale.conf
  echo cuore-vm >/etc/hostname
  systemctl enable NetworkManager
  useradd -m -G wheel '$VM_USER'
  printf '%s:%s\n' '$VM_USER' '$VM_PASSWORD' | chpasswd
  echo '%wheel ALL=(ALL:ALL) ALL' >/etc/sudoers.d/00_wheel
  install -D /usr/share/limine/BOOTX64.EFI /boot/EFI/BOOT/BOOTX64.EFI
"

step "Cuore, with install.sh"
mkdir -p /mnt/root/cuore
curl -fsS "$SERVER/cuore.tar" | tar -x -C /mnt/root/cuore
extras=()
if [[ ${VM_CHOOSE:-0} == 1 ]]; then
  extras=(--choose)
elif [[ -n ${VM_CHOICES:-} ]]; then
  tr ',' '\n' <<<"$VM_CHOICES" >/mnt/root/choices
  extras=(--choices /root/choices)
fi
curl -fsS "$SERVER/dev-key.asc" -o /mnt/root/dev-key.asc
arch-chroot /mnt bash -x /root/cuore/install.sh --user "$VM_USER" --terminal "$VM_TERMINAL" \
  --repo "$SERVER/repo" --trust-key /root/dev-key.asc "${extras[@]}"

step "Done"
cp /mnt/var/log/cuore-install.log /mnt/root/ 2>/dev/null || true
sync
umount -R /mnt
cryptsetup close root
echo "CUORE-AUTOINSTALL-OK"
poweroff
