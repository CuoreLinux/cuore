echo "Start the speaker EQ with the desktop, not before it"

# The installed copy asked for default.target, where EasyEffects has no display
# and crashes. Replace it and move its link to graphical-session.target.
unit="$HOME/.config/systemd/user/cuore-speaker-eq.service"

if [[ -f $unit ]] && ! grep -q '^WantedBy=graphical-session.target$' "$unit"; then
  install -Dm644 "$CUORE_PATH/default/systemd/user/cuore-speaker-eq.service" "$unit"
  rm -f "$HOME/.config/systemd/user/default.target.wants/cuore-speaker-eq.service"
  mkdir -p "$HOME/.config/systemd/user/graphical-session.target.wants"
  ln -sf "$unit" "$HOME/.config/systemd/user/graphical-session.target.wants/cuore-speaker-eq.service"
  # No user manager to talk to during an update over SSH; the links above are
  # what the next login reads.
  systemctl --user daemon-reload 2>/dev/null || true
  systemctl --user reset-failed cuore-speaker-eq.service 2>/dev/null || true
  systemctl --user start cuore-speaker-eq.service 2>/dev/null || true
fi
