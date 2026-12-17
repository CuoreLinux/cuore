# The text size the installer's Text and pointer size screen picked (D147). It
# sets the shell, GTK and terminals together, and GTK needs the session, so it
# runs at first login.
text_size=$(sed -n 's/^text_size=//p' "$HOME/.local/state/cuore/install-look" 2>/dev/null | head -n 1)
if [[ $text_size =~ ^[0-9]+$ && $text_size != 12 ]]; then
  cuore-display-text-size "$text_size" >/dev/null
fi
