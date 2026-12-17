# A default keyring without a password, so nothing asks for one. Only on an
# encrypted disk, where the disk protects it; otherwise the first login creates
# one encrypted with the account password (install/login/sddm.sh, D191).
if cuore-disk-encrypted; then
  KEYRING_DIR="$HOME/.local/share/keyrings"
  KEYRING_FILE="$KEYRING_DIR/Default_keyring.keyring"
  DEFAULT_FILE="$KEYRING_DIR/default"

  mkdir -p "$KEYRING_DIR"

  if [[ ! -f $KEYRING_FILE ]]; then
    cat > "$KEYRING_FILE" <<KEYRING
[keyring]
display-name=Default keyring
ctime=$(date +%s)
mtime=0
lock-on-idle=false
lock-after=false
KEYRING
  fi

  if [[ ! -f $DEFAULT_FILE ]]; then
    cat > "$DEFAULT_FILE" <<KEYRING
Default_keyring
KEYRING
  fi

  chmod 700 "$KEYRING_DIR"
  chmod 600 "$KEYRING_FILE"
  chmod 644 "$DEFAULT_FILE"
fi
