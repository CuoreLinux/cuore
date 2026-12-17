# The pointer size the installer's Text and pointer size screen picked (D147).
# Hyprland reads it at login, so it is in place before the first session; the
# text size needs that session (GTK) and is applied at first login instead
# (first-run/text-size.sh).
pointer_size=$(sed -n 's/^pointer_size=//p' "$HOME/.local/state/cuore/install-look" 2>/dev/null | head -n 1)
if [[ $pointer_size =~ ^[0-9]+$ && $pointer_size != 24 ]]; then
  cuore-display-cursor-size "$pointer_size" >/dev/null
fi
