#!/bin/bash
# Installs Cuore on a fresh, minimal Arch Linux system.
#
#   sudo ./install.sh --user NAME --terminal foot|alacritty|ghostty|kitty
#                     [--full-name NAME] [--email ADDRESS] [--repo URL]
#                     [--theme NAME] [--text-size 12|14|16|20] [--pointer-size 24|32|48]
#                     [--choose | --choices FILE] [--trust-key FILE] [--dry-run]
#
# Run it from a Cuore checkout on a plain Arch install made with archinstall:
# UEFI, Limine, root on btrfs (subvolume @), optionally inside LUKS. It replays
# what the Cuore ISO does after Arch is on the disk: trust Cuore's signing key
# (shipped in this checkout, so it isn't fetched from the repository it
# verifies), add Cuore's package repository, install the system-only base
# (no apps; D75) plus the terminal you pick, write Limine's command line from
# the actual disks, run cuore-apply-system and cuore-provision-user, and set up
# the login screen (always shown, encrypted disk or not).
#
# --theme, --text-size and --pointer-size are what the ISO's Theme and Text and
# pointer size screens ask (D147); the defaults are Cuore, 12 and 24.
#
# --choose shows the chooser during the install; --choices FILE takes a list of
# extras made with `cuore choose --pick-only`. Either way they're installed as
# the user once their account is set up, the way the ISO will (D92).
#
# --trust-key FILE also trusts that public key, after Cuore's own: only for a
# development repository (cuore-pkgs' local builds are signed with its
# development key, D134). Published packages need only Cuore's key.
#
# --dry-run prints what would happen and changes nothing.

set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# $arch is pacman's, written literally into pacman.conf.
# shellcheck disable=SC2016
REPO_DEFAULT='https://github.com/CuoreLinux/cuore-pkgs/releases/download/stable-$arch'
TERMINALS=(alacritty foot ghostty kitty)

user=""
terminal=""
full_name=""
email=""
repo=$REPO_DEFAULT
choose_now=0
theme=cuore
text_size=12
pointer_size=24
choices_file=""
trust_key=""
trust_key_fpr=""
dry_run=${CUORE_INSTALL_DRY_RUN:-0}
os_release=${CUORE_OS_RELEASE:-/etc/os-release}

usage() {
  sed -n '2,25p' "$0" | sed 's/^# \{0,1\}//'
}

die() {
  echo "install.sh: $*" >&2
  exit 1
}

trap 'echo "install.sh: failed at line $LINENO: $BASH_COMMAND" >&2' ERR

run() {
  if ((dry_run)); then
    printf 'would run: %s\n' "$*"
  else
    "$@"
  fi
}

write_file() { # path content
  if ((dry_run)); then
    printf 'would write %s:\n%s\n' "$1" "$2"
  else
    install -d "$(dirname -- "$1")"
    printf '%s\n' "$2" >"$1"
  fi
}

while (($# > 0)); do
  case $1 in
    --user)
      user=${2:-}
      shift 2
      ;;
    --terminal)
      terminal=${2:-}
      shift 2
      ;;
    --full-name)
      full_name=${2:-}
      shift 2
      ;;
    --email)
      email=${2:-}
      shift 2
      ;;
    --repo)
      repo=${2:-}
      shift 2
      ;;
    --theme)
      theme=${2:-}
      shift 2
      ;;
    --text-size)
      text_size=${2:-}
      shift 2
      ;;
    --pointer-size)
      pointer_size=${2:-}
      shift 2
      ;;
    --trust-key)
      trust_key=${2:-}
      shift 2
      ;;
    --choose)
      choose_now=1
      shift
      ;;
    --choices)
      choices_file=${2:-}
      shift 2
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 2
      ;;
  esac
done

[[ -n $user ]] || {
  usage >&2
  exit 2
}
[[ " ${TERMINALS[*]} " == *" $terminal "* ]] || {
  echo "install.sh: pick a terminal with --terminal: ${TERMINALS[*]}" >&2
  exit 2
}
[[ $user =~ ^[a-z_][a-z0-9_-]*$ ]] || die "not a valid user name: $user"
[[ $theme =~ ^[a-z0-9-]+$ && -f $ROOT/themes/$theme/colors.toml ]] || {
  echo "install.sh: not a Cuore theme: $theme (see themes/)" >&2
  exit 2
}
[[ " 12 14 16 20 " == *" $text_size "* ]] || {
  echo "install.sh: --text-size is 12, 14, 16 or 20" >&2
  exit 2
}
[[ " 24 32 48 " == *" $pointer_size "* ]] || {
  echo "install.sh: --pointer-size is 24, 32 or 48" >&2
  exit 2
}
[[ -z $choices_file || -r $choices_file ]] || die "can't read $choices_file"
if [[ -n $trust_key ]]; then
  [[ -r $trust_key ]] || {
    echo "install.sh: can't read the key $trust_key" >&2
    exit 2
  }
  # Read in a throwaway keyring, so no ~/.gnupg is made for root.
  key_home=$(mktemp -d)
  trust_key_fpr=$(gpg --homedir "$key_home" --show-keys --with-colons "$trust_key" 2>/dev/null | awk -F: '/^fpr/ { print $10; exit }')
  rm -rf "${key_home:?}"
  [[ $trust_key_fpr =~ ^[0-9A-F]{40}$ ]] || die "$trust_key holds no public key"
fi

# Only plain Arch. This also keeps it off machines already running another
# Hyprland distribution, including a developer's own.
# shellcheck disable=SC1090
id=$(. "$os_release" && echo "${ID:-}")
[[ $id == "arch" ]] || die "this isn't a plain Arch Linux system (ID=${id:-unknown}); refusing"
((dry_run)) || ((EUID == 0)) || die "run it as root (sudo)"
((dry_run)) || [[ -d /sys/firmware/efi ]] || die "Cuore needs UEFI"
id "$user" >/dev/null 2>&1 || ((dry_run)) || die "no user named $user; create it first"

# The boot command line, worked out from the disks the way the ISO does: root
# is the btrfs subvolume @, inside LUKS when the disk is encrypted, opened by
# the encrypt hook in cuore-settings' mkinitcpio drop-in as cuore_root.
root_source=$(findmnt -no SOURCE /)
root_fstype=$(findmnt -no FSTYPE /)
root_options=$(findmnt -no OPTIONS /)
root_device=${root_source%%[*}
[[ $root_fstype == "btrfs" ]] || die "root isn't btrfs ($root_fstype)"
[[ ,$root_options, == *",subvol=/@,"* ]] || die "root isn't the btrfs subvolume @"

encrypted=0
if [[ $(lsblk -dno TYPE "$root_device") == "crypt" ]]; then
  encrypted=1
  backing=$(cryptsetup status "$root_device" | awk '$1 == "device:" {print $2}')
  luks_uuid=$(blkid -s UUID -o value "$backing")
  [[ -n $luks_uuid ]] || die "can't find the LUKS UUID behind $root_device"
  cmdline="cryptdevice=UUID=$luks_uuid:cuore_root root=/dev/mapper/cuore_root zswap.enabled=0 rootflags=subvol=@ rw rootfstype=btrfs"
else
  btrfs_uuid=$(blkid -s UUID -o value "$root_device")
  cmdline="root=UUID=$btrfs_uuid zswap.enabled=0 rootflags=subvol=@ rw rootfstype=btrfs"
fi

key=$(tr -d '[:space:]' <"$ROOT/default/pacman/signing-key")
mapfile -t base < <(grep -v '^#' "$ROOT/install/cuore-base.packages" | grep -v '^$')

echo "Installing Cuore for $user with $terminal ($( ((encrypted)) && echo encrypted || echo unencrypted) disk)"

# 1. Trust Cuore's key and add its repository.
run pacman-key --add "$ROOT/default/pacman/signing-key.asc"
run pacman-key --lsign-key "$key"
if [[ -n $trust_key ]]; then
  run pacman-key --add "$trust_key"
  run pacman-key --lsign-key "$trust_key_fpr"
fi
if ! grep -q '^\[cuore\]' /etc/pacman.conf 2>/dev/null || ((dry_run)); then
  if ((dry_run)); then
    printf 'would add to /etc/pacman.conf: [cuore] Server = %s\n' "$repo"
  else
    printf '\n[cuore]\nServer = %s\n' "$repo" >>/etc/pacman.conf
  fi
fi

# 2. The system (no apps) and the chosen terminal. Never a partial upgrade
# (D129): the keyring first, as Arch advises for an older install, then the
# whole system, then Cuore.
run pacman -Sy --noconfirm --needed archlinux-keyring
run pacman -Su --noconfirm
run pacman -S --noconfirm --needed cuore-keyring cuore-settings cuore "${base[@]}" "$terminal"

# 3. Limine's command line and the initramfs crypttab, then setup as the ISO does.
limine_defaults=$(sed "s|@@CMDLINE@@|$cmdline|" "$ROOT/default/limine/default.conf")
write_file /etc/default/limine "$limine_defaults"
write_file /etc/kernel/cmdline "$cmdline"
if ((encrypted)); then
  write_file /etc/crypttab.initramfs "cuore_root  UUID=$luks_uuid  none  luks,discard"
fi
# The same environment the ISO's installer gives its setup steps, with the log
# also on the console so a failure says why.
setup_env=(
  CUORE_PATH=/usr/share/cuore CUORE_INSTALL=/usr/share/cuore/install
  CUORE_INSTALL_USER="$user" CUORE_MIRROR=stable
  CUORE_USER_NAME="$full_name" CUORE_USER_EMAIL="$email"
  CUORE_INSTALL_LOG_FILE=/var/log/cuore-install.log CUORE_LOG_TO_STDOUT=1
)
home=$(getent passwd "$user" | cut -d: -f6 || true)
run env --unset=XDG_RUNTIME_DIR "${setup_env[@]}" cuore-apply-system --install-user "$user" --first-install
# Setup writes the channel's pacman.conf, which names Cuore's published
# repository; a repository given with --repo (a mirror, or the VM's local one)
# is kept (D99).
if [[ $repo != "$REPO_DEFAULT" ]]; then
  run sed -i "/^\[cuore\]/,/^\[/ s|^Server = .*|Server = $repo|" /etc/pacman.conf
fi
# The user usually existed before Cuore did, so /etc/skel (filled by Cuore's
# packages) never reached their home: copy it in, never overwriting a file.
run runuser -u "$user" -- cp -a --update=none /etc/skel/. "${home:-/home/$user}/"
# The theme and sizes picked, for the user setup and the first login (D147).
look="${home:-/home/$user}/.local/state/cuore/install-look"
run runuser -u "$user" -- mkdir -p "$(dirname -- "$look")"
write_file "$look" "$(printf 'theme=%s\ntext_size=%s\npointer_size=%s' "$theme" "$text_size" "$pointer_size")"
run chown "$user:" "$look"
run runuser -u "$user" -- env --unset=XDG_RUNTIME_DIR "${setup_env[@]}" \
  HOME="${home:-/home/$user}" USER="$user" LOGNAME="$user" SHELL=/bin/bash \
  cuore-provision-user --force --first-install

# 4. The extras the user chose. They're installed as the user, through cuore
# choose, exactly as they would be later. For that one step the user may use
# sudo without a password, so pacman and yay don't stop the install to ask; the
# permission is removed as soon as the step ends, and on any exit.
user_env=(env --unset=XDG_RUNTIME_DIR "${setup_env[@]}" HOME="${home:-/home/$user}"
  USER="$user" LOGNAME="$user" SHELL=/bin/bash)
picks=/var/tmp/cuore-choices
if ((choose_now)); then
  run rm -f "$picks"
  # On the console itself: the installer's own output may be going to a log.
  if ((dry_run)); then
    run runuser -u "$user" -- "${user_env[@]}" cuore-choose --pick-only "$picks"
  elif ! runuser -u "$user" -- "${user_env[@]}" cuore-choose --pick-only "$picks" </dev/tty >/dev/tty 2>&1; then
    echo "install.sh: the chooser didn't start; add extras after the first login with cuore choose" >&2
  fi
  if ((dry_run)) || [[ -s $picks ]]; then
    choices_file=$picks
  fi
elif [[ -n $choices_file ]]; then
  # The user installs from it, so it needs a copy they can read.
  run install -m 644 "$choices_file" "$picks"
  choices_file=$picks
fi
if [[ -n $choices_file ]]; then
  # sudo reads sudoers.d in name order and the last matching rule wins, so this
  # name must sort after any other, such as archinstall's "wheel".
  sudoers=/etc/sudoers.d/zz-cuore-install-extras
  ((dry_run)) || trap 'rm -f /etc/sudoers.d/zz-cuore-install-extras' EXIT
  # Cuore's pacman.conf may add repositories (multilib) whose lists aren't
  # here yet, and nothing is installed onto an out-of-date system (D129): if
  # the update fails, the extras wait for cuore choose after the first login.
  if run pacman -Syu --noconfirm; then
    write_file "$sudoers" "$user ALL=(ALL:ALL) NOPASSWD: ALL"
    run chmod 440 "$sudoers"
    if ! run runuser -u "$user" -- "${user_env[@]}" CUORE_INSTALLING=1 cuore-choose --from "$choices_file" --yes; then
      echo "install.sh: some extras didn't install; add them after the first login with cuore choose" >&2
    fi
    run rm -f "$sudoers"
  else
    echo "install.sh: the system couldn't be updated, so no extras were installed; add them after the first login with cuore choose" >&2
  fi
fi

# 5. Login: the ISO's SDDM settings, and never auto-login: the login screen
# shows on every boot, after the disk password too. Cuore's login screen only
# asks for a password and logs in SDDM's last user, so the user is recorded as
# that, or a fresh install couldn't log in.
write_file /etc/sddm.conf.d/99-cuore-login.conf $'[Theme]\nCurrent=cuore\n\n[Users]\nRememberLastUser=true\nRememberLastSession=true'
write_file /var/lib/sddm/state.conf "$(printf '[Last]\nSession=cuore.desktop\nUser=%s' "$user")"
run chown -R sddm:sddm /var/lib/sddm
run systemctl enable sddm.service

# 6. Boot entries with the new command line, including snapshots.
# Cuore's Limine look (colours, branding); limine-update keeps it and adds the
# boot entries below it, as on the ISO.
run install -Dm644 /usr/share/cuore/default/limine/limine.conf /boot/limine.conf
run limine-update
run btrfs quota disable /

echo "Cuore is installed. Reboot to start it."
