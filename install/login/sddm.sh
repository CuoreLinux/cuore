# The keyring that holds saved passwords (browsers, mail, Wi-Fi for apps) is
# protected by one of two things (DECISIONS D191):
#
# On an encrypted disk, the disk is the protection. The default keyring has no
# password, so nothing ever asks for one, and the login screen's own keyring
# lines go: a password login would otherwise create a second, encrypted keyring
# that conflicts with it. There is no autologin (D84).
#
# On a disk that isn't encrypted, anyone holding the disk could read a keyring
# without a password. The login screen's lines stay, so the first login creates
# the keyring encrypted with the account password and every login unlocks it;
# passwd keeps the two passwords the same.
if cuore-disk-encrypted; then
  if [[ -f /etc/pam.d/sddm ]]; then
    sed -i '/-auth.*pam_gnome_keyring\.so/d' /etc/pam.d/sddm
    sed -i '/-password.*pam_gnome_keyring\.so/d' /etc/pam.d/sddm
  fi
elif [[ -f /etc/pam.d/passwd ]] && ! grep -q 'pam_gnome_keyring\.so' /etc/pam.d/passwd; then
  printf '%s\n' 'password	optional	pam_gnome_keyring.so' >>/etc/pam.d/passwd
fi
