# A keyboard light that reports its own key goes out after sleep unless the
# level chosen by hand is tracked (D80, D193). A fix for a fault, so such a
# keyboard gets it by itself (D194); Remove > Hardware takes it out. No user
# manager runs during installation, so the service is linked in by hand and
# starts with the first login.
if cuore-hw-keyboard-backlight; then
  units="$HOME/.config/systemd/user"
  install -Dm644 "$CUORE_PATH/default/systemd/user/cuore-keyboard-light-sync.service" \
    "$units/cuore-keyboard-light-sync.service"
  mkdir -p "$units/default.target.wants"
  ln -sf "$units/cuore-keyboard-light-sync.service" "$units/default.target.wants/cuore-keyboard-light-sync.service"
fi
