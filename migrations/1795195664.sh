echo "Restart the keyboard light sync so it keeps its level where the wake step reads it"

# The running copy still writes to the old place. No user manager answers
# during an update over SSH; the next login starts the new one anyway.
if [[ -f $HOME/.config/systemd/user/cuore-keyboard-light-sync.service ]]; then
  systemctl --user try-restart cuore-keyboard-light-sync.service 2>/dev/null || true
fi
