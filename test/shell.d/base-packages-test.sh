#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

base="$ROOT/install/cuore-base.packages"
packages=$(grep -v '^#' "$base" | grep -v '^$')

# Apps and tools are choices (D75); none of them may be in what the ISO installs.
apps=(chromium firefox foot alacritty ghostty kitty nautilus nvim mpv imv evince
  libreoffice-fresh obsidian obs-studio kdenlive pinta xournalpp docker lazygit
  lazydocker btop tmux mise-bin ruby clang llvm localsend cliamp aether
  omacalc omacut omawrite yay)
for app in "${apps[@]}"; do
  ! grep -qxF "$app" <<<"$packages" || fail "the base installs no app" "$app is in $base"
done
pass "the base installs no app"

for needed in hyprland quickshell cuore-sddm plymouth limine snapper; do
  grep -qxF "$needed" <<<"$packages" || grep -qxF "$needed" "$ROOT/install/cuore-other.packages" ||
    fail "the base keeps the desktop" "$needed is missing"
done
pass "the base keeps the desktop"

# The login manager is Cuore's build of sddm (D212): Arch's 0.21.0
# loses about one login in ten to a race, and the two cannot be installed
# together, so the list must name exactly one of them.
grep -qxF cuore-sddm <<<"$packages" || fail "the login manager is Cuore's build of sddm"
! grep -qxF sddm <<<"$packages" || fail "Arch's sddm is not installed next to Cuore's build" "both are in $base"
pass "the login manager is Cuore's build of sddm"

! grep -qE '^linux-cuore' "$ROOT/install/cuore-other.packages" || fail "the kernel is Arch's linux"
grep -qxF linux "$ROOT/install/cuore-other.packages" || fail "the kernel is Arch's linux"
pass "the kernel is Arch's linux"

# Every family the system font settings name comes with the base (D159): without
# Liberation, sans-serif fell through to the last-resort Arabic font.
fonts="$ROOT/default/fontconfig/conf.avail/50-cuore.conf"
declare -A font_package=(
  ["Liberation Sans"]=ttf-liberation ["Liberation Serif"]=ttf-liberation
  ["JetBrainsMono Nerd Font"]=ttf-jetbrains-mono-nerd ["Noto Color Emoji"]=noto-fonts-emoji
  ["Noto Naskh Arabic"]=noto-fonts ["Noto Nastaliq Urdu"]=noto-fonts
)
while read -r family; do
  [[ $family =~ ^(sans-serif|serif|monospace|system-ui|ui-monospace|-apple-system|BlinkMacSystemFont)$ ]] && continue
  package=${font_package[$family]:-}
  [[ -n $package ]] || fail "every font the settings name comes with the base" "$family has no known package"
  [[ -z $package ]] || grep -qxF "$package" <<<"$packages" ||
    fail "every font the settings name comes with the base" "$family needs $package"
done < <(grep -oP '<(string|family)>\K[^<]+' "$fonts" | grep -v '^\(ar\|ur\)$' | sort -u)
pass "every font the settings name comes with the base"
