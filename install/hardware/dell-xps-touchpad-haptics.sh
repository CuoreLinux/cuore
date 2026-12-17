# The touchpad haptics tool was only on upstream's own package server, so Cuore
# doesn't install it (D109). The touchpad itself works without it.
if cuore-hw-dell-xps-haptic-touchpad; then
  echo "Touchpad haptics settings for this Dell XPS aren't available in Cuore yet."
fi
