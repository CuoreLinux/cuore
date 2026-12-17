echo "Move from a theme Cuore no longer ships to the Cuore theme"

# Cuore ships its own themes only (D204). A system still on one of the removed
# ones would be left with a theme the next theme change cannot find. A theme of
# the same name that the user installed or made themselves is theirs and stays.
removed="catppuccin catppuccin-latte ethereal everforest flexoki-light gruvbox gruvbox-dark kanagawa labwc-teal larkbook-dark larkbook-light last-horizon lupine matte-black miasma nord osaka-jade retro-82 rose-pine solitude surface-blue tokyo-night tokyo-night-moon vantablack white"

name_file="$HOME/.local/state/cuore/current/theme.name"
current=$(cat "$name_file" 2>/dev/null || true)

if [[ -n $current && " $removed " == *" $current "* && ! -d $HOME/.config/cuore/themes/$current ]]; then
  cuore-theme-set cuore
  cuore-notification-send -g 󰸌 -u normal "Theme changed to Cuore" \
    "Cuore no longer ships the $current theme. Pick another under Style > Theme." || true
fi
