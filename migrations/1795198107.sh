echo "Apply the wake and keyboard light fixes on laptops that need them"

# Both were options someone could miss (D194). A system that already has one
# is left as it is.
if cuore-hw-thinkpad-t14s-gen2a && [[ ! -f /etc/udev/rules.d/90-cuore-no-d3cold.rules ]]; then
  cuore-install-hardware-t14s-sleep
fi

units="$HOME/.config/systemd/user"
if cuore-hw-keyboard-backlight && [[ ! -f $units/cuore-keyboard-light-sync.service ]]; then
  install -Dm644 "$CUORE_PATH/default/systemd/user/cuore-keyboard-light-sync.service" \
    "$units/cuore-keyboard-light-sync.service"
  mkdir -p "$units/default.target.wants"
  ln -sf "$units/cuore-keyboard-light-sync.service" "$units/default.target.wants/cuore-keyboard-light-sync.service"
  # No user manager answers during an update over SSH; the next login starts it.
  systemctl --user daemon-reload 2>/dev/null || true
  systemctl --user start cuore-keyboard-light-sync.service 2>/dev/null || true
fi
