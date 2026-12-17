# Setup user theme folder and seed the default only when no theme exists yet.
# The installer's Theme screen (or install.sh --theme) leaves its pick in
# install-look (D147); Cuore is the default.
mkdir -p ~/.config/cuore/themes

if [[ ! -s $HOME/.local/state/cuore/current/theme.name ]]; then
  theme=$(sed -n 's/^theme=//p' "$HOME/.local/state/cuore/install-look" 2>/dev/null | head -n 1)
  [[ $theme =~ ^[a-z0-9-]+$ && -f ${CUORE_PATH:-/usr/share/cuore}/themes/$theme/colors.toml ]] || theme=cuore
  # The ISO chroot runs without a live session to notify.
  if [[ ${CUORE_SETUP_CONTEXT:-runtime} != "runtime" ]]; then
    CUORE_THEME_HEADLESS=1 cuore-theme-set "$theme"
    rm -f ~/.config/chromium/SingletonLock # otherwise archiso owns the Chromium singleton
  else
    cuore-theme-set "$theme"
  fi
fi
cuore-theme-set-pi --activate

mkdir -p ~/.config/btop/themes
ln -snf "$HOME/.local/state/cuore/current/theme/btop.theme" ~/.config/btop/themes/current.theme
