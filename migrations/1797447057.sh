echo "Move to Cuore's build of the login manager"

# Cuore installs cuore-sddm, Arch's sddm with one upstream fix for a login that
# stalls for half a minute and loses its desktop a minute later (D212,
# D213). The package replaces sddm, but pacman does not act on that by itself:
# Cuore's repository comes after Arch's, and a replacement is only looked for
# up to the repository that still has the package of the old name. So a system
# installed before the change is moved over here.
#
# Only a system that has Arch's sddm and can see cuore-sddm is touched. One
# that cannot see it yet (another channel, no network) keeps what it has; the
# migration is done either way, and `cuore reinstall pkgs` brings the package
# in later from the base list.
if pacman -Q cuore-sddm &>/dev/null; then
  exit 0
fi
if ! pacman -Q sddm &>/dev/null || ! pacman -Si cuore-sddm &>/dev/null; then
  exit 0
fi

# The settings files the two packages share. Removing sddm sets an edited one
# aside as .pacsave and the new package brings its own, which would undo what
# the install did to them: the keyring lines taken out of the login on an
# encrypted disk (D191) and the lockout lines. They are kept and put back.
root=${CUORE_SDDM_MIGRATION_ROOT:-}
settings=(
  /etc/pam.d/sddm
  /etc/pam.d/sddm-autologin
  /etc/pam.d/sddm-greeter
  /usr/share/sddm/scripts/Xsetup
  /usr/share/sddm/scripts/Xstop
)
kept=$(mktemp -d)
trap 'rm -rf "$kept"' EXIT
for i in "${!settings[@]}"; do
  [[ ! -f $root${settings[i]} ]] || cp "$root${settings[i]}" "$kept/$i"
done

# --ask 4 answers yes to "cuore-sddm and sddm are in conflict. Remove sddm?",
# which --noconfirm alone would answer with no. The programs are at the same
# paths, so the running login manager is not disturbed; the new one starts at
# the next boot.
sudo env CUORE_UPDATE_PACMAN=1 pacman -S --needed --noconfirm --ask 4 cuore-sddm

for i in "${!settings[@]}"; do
  file=$root${settings[i]}
  [[ -f $kept/$i ]] || continue
  # cp onto the file keeps the owner and mode the package gave it.
  cmp -s "$kept/$i" "$file" || sudo cp "$kept/$i" "$file"
  if [[ -f $file.pacsave ]] && cmp -s "$kept/$i" "$file.pacsave"; then
    sudo rm -f "$file.pacsave"
  fi
done
