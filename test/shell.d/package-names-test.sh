#!/bin/bash
# Every package name Cuore hands to pacman or the AUR helper is one a
# repository Cuore uses carries, and comes from the place it is installed from.
# tools/package-names finds the names; tests/package-names.tsv is the last look
# at the repositories (tools/package-names check, which needs the network). A
# new name fails here until that look has been taken.

source "$(dirname "$0")/base-test.sh"

known="$ROOT/tests/package-names.tsv"
[[ -f $known ]] || fail "the checked list of package names exists"
names=$("$ROOT/tools/package-names" list) || fail "tools/package-names lists the names"
(($(cut -f1 <<<"$names" | sort -u | wc -l) > 200)) || fail "the names are found" "$(cut -f1 <<<"$names" | sort -u | wc -l) names"

# The ways Cuore writes an install must all be read.
for expected in "base-devel	pacman	bin/cuore-pkg-aur-add" "zen-browser-bin	aur	bin/cuore-install-browser" \
  "bitwarden-cli	pacman	default/cuore/cuore-menu.jsonc" "lmstudio-bin	aur	default/cuore/cuore-menu.jsonc" \
  "nvidia-open-dkms	pacman	install/hardware/nvidia.sh" "ollama-cuda	pacman	default/cuore/cuore-menu.jsonc" \
  "libfprint	pacman	bin/cuore-setup-security-fingerprint" "inotify-tools	pacman	install/cuore-base.packages"; do
  grep -qxF -- "$expected" <<<"$names" || fail "the list reads every way an install is written" "not found: $expected"
done
pass "tools/package-names reads every way an install is written"

declare -A where=()
while IFS=$'\t' read -r name repo; do
  [[ -z $name || $name == \#* ]] && continue
  where[$name]=$repo
done <"$known"
declare -A excused=()
while IFS=$'\t' read -r name ticket; do
  [[ -z $name || $name == \#* ]] && continue
  [[ -n $ticket ]] || fail "a known missing name carries its ticket" "$name"
  excused[$name]=1
done <"$ROOT/tests/package-names-known-missing.txt"
mapfile -t aur_only < <(grep -v '^#' "$ROOT/tests/aur-only-packages.txt")

errors=""
while IFS=$'\t' read -r name how file; do
  repo=${where[$name]:-}
  if [[ -z $repo ]]; then
    errors+="$name ($file): not looked up yet; run tools/package-names check"$'\n'
  elif [[ $repo == MISSING ]]; then
    errors+="$name ($file): no repository Cuore uses carries it"$'\n'
  elif [[ $repo == "known missing"* ]]; then
    [[ -n ${excused[$name]:-} ]] || errors+="$name ($file): marked known missing without an entry in the known-missing list"$'\n'
  elif [[ $how == pacman && $repo == aur ]]; then
    errors+="$name ($file): only in the AUR, but installed with pacman"$'\n'
  fi
done <<<"$names"
[[ -z $errors ]] || fail "every package Cuore installs exists where it is installed from" "$errors"
pass "every package Cuore installs exists where it is installed from"

# The AUR-only list other tests read says the same as the look at the repositories.
for name in "${!where[@]}"; do
  [[ ${where[$name]} == aur ]] || continue
  [[ " ${aur_only[*]} " == *" $name "* ]] || fail "an AUR package is in tests/aur-only-packages.txt" "$name"
done
for name in "${aur_only[@]}"; do
  [[ -z ${where[$name]:-} || ${where[$name]} == aur ]] ||
    fail "tests/aur-only-packages.txt names only AUR packages" "$name is in ${where[$name]}"
done
pass "the AUR-only list agrees with the repositories"
