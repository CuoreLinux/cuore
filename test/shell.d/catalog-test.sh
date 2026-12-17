#!/bin/bash
# The chooser's catalog (default/cuore/catalog.tsv, D90): every row is complete
# and well formed, names only commands Cuore ships, shortcuts Cuore binds, and
# packages from the source it claims, and offers nothing D85 excludes.

source "$(dirname "$0")/base-test.sh"

catalog="$ROOT/default/cuore/catalog.tsv"
[[ -f $catalog ]] || fail "the catalog ships in default/cuore"
mapfile -t aur_only < <(grep -v '^#' "$ROOT/tests/aur-only-packages.txt")
is_aur_only() { [[ " ${aur_only[*]} " == *" $1 "* ]]; }
bindings=$(cat "$ROOT"/default/hypr/bindings/*.lua)
groups=" browsers editors terminals apps video webapps ai dev terminal-tools games hardware "

# A command a row names must be one Cuore ships, or one of the few shell
# builtins and tools a check uses.
command_exists() {
  local first=${1%% *}
  [[ -x $ROOT/bin/$first ]] || [[ $first == test || $first == compgen ]]
}

declare -A all_ids=()
while IFS=$'\t' read -r id _; do
  all_ids[$id]=1
done < <(grep -v -e '^#' -e '^$' "$catalog")

declare -A seen=()
rows=0
errors=""
while IFS= read -r line; do
  [[ -z $line || $line == \#* ]] && continue
  rows=$((rows + 1))
  IFS=$'\t' read -r -a f <<<"$line"
  id=${f[0]}
  if ((${#f[@]} != 14)); then
    errors+="$id: has ${#f[@]} columns, not 14"$'\n'
    continue
  fi
  group=${f[1]} name=${f[2]} description=${f[3]} maker=${f[4]} source=${f[5]} licence=${f[6]}
  what=${f[7]} install=${f[8]} remove=${f[9]} check=${f[10]} needs=${f[11]} keys=${f[12]} when=${f[13]}

  [[ $id =~ ^[a-z0-9][a-z0-9-]*$ ]] || errors+="$id: id isn't lowercase letters, digits and dashes"$'\n'
  [[ -z ${seen[$id]:-} ]] || errors+="$id: id is used twice"$'\n'
  seen[$id]=1
  [[ $groups == *" $group "* ]] || errors+="$id: unknown group $group"$'\n'
  for value in "$name" "$description" "$maker"; do
    [[ -n $value && $value != - ]] || errors+="$id: name, description and maker are required"$'\n'
  done
  [[ $description != *,* ]] || errors+="$id: description has a comma"$'\n'
  [[ $licence == open || $licence == closed ]] || errors+="$id: licence is $licence"$'\n'

  case $source in
  arch | aur | cuore)
    if [[ $what != - ]]; then
      for package in $what; do
        if [[ $source == aur ]] && ! is_aur_only "$package"; then
          errors+="$id: $package is marked AUR but isn't in tests/aur-only-packages.txt"$'\n'
        elif [[ $source == arch ]] && is_aur_only "$package"; then
          errors+="$id: $package is in the AUR, not Arch's repositories"$'\n'
        fi
      done
    elif [[ $source != cuore || $install == - ]]; then
      errors+="$id: no packages and no install command"$'\n'
    fi
    ;;
  web) [[ $what =~ ^https://[^[:space:]]+$ ]] || errors+="$id: web app address isn't https"$'\n' ;;
  mise) [[ $what =~ ^[^[:space:]]+\ [a-z0-9_-]+$ ]] || errors+="$id: mise needs a package and a command"$'\n' ;;
  *) errors+="$id: unknown source $source"$'\n' ;;
  esac

  for command in "$install" "$remove" "$check" "$when"; do
    [[ $command == - ]] || command_exists "$command" || errors+="$id: ${command%% *} doesn't exist"$'\n'
  done
  if [[ $needs != - ]]; then
    for need in $needs; do
      [[ $need == chromium-browser || -n ${all_ids[$need]:-} ]] ||
        errors+="$id: needs unknown $need"$'\n'
    done
  fi
  [[ $keys == - || $bindings == *"\"$keys\""* ]] || errors+="$id: $keys isn't bound in default/hypr/bindings"$'\n'
  [[ $source != web || $needs == *chromium-browser* ]] || errors+="$id: a web app needs a Chromium-based browser"$'\n'
done <"$catalog"

[[ -z $errors ]] || fail "every catalog row is complete and well formed" "$errors"
((rows >= 100)) || fail "the catalog has every extra" "only $rows rows"
pass "all $rows catalog rows are complete and name only real commands and bindings"

# Every group the chooser shows has something in it.
for group in $groups; do
  awk -F'\t' -v g="$group" '!/^#/ && $2 == g { found = 1 } END { exit !found }' "$catalog" ||
    fail "the $group group has extras"
done
pass "every group has extras"

# Nothing from the companies and people D85 excludes.
excluded=$(grep -v '^#' "$catalog" | grep -i -E 'openai|chatgpt|codex|grok|xai|twitter|x\.com|meta platforms|whatsapp|muse|microsoft|copilot|vs ?code|edge|minecraft|xbox|37signals|basecamp|hey\.com|once|aether|cliamp|rails|ruby|geforce|lutris|heroic|battle\.net' || true)
[[ -z $excluded ]] || fail "the catalog offers nothing D85 excludes" "$excluded"
pass "the catalog offers nothing D85 excludes"

# Every extra from Cuore's own repository is built there: checked against the
# cuore-pkgs checkout when it sits next to this one (not in CI or the container).
pkgs=$ROOT/../cuore-pkgs/pkgbuilds
if [[ -d $pkgs ]]; then
  missing=$(awk -F'\t' '!/^#/ && $6 == "cuore" && $8 != "-" { print $8 }' "$catalog" | tr ' ' '\n' | while read -r package; do
    [[ -z $package || -f $pkgs/$package/PKGBUILD ]] || echo "$package"
  done)
  [[ -z $missing ]] || fail "every extra from Cuore's repository has a PKGBUILD in cuore-pkgs" "$missing"
  pass "every extra from Cuore's repository has a PKGBUILD in cuore-pkgs"
fi

# Games (D121): Sprawl is the only one in the chooser; Steam and RetroArch stay
# in Install > Gaming.
[[ $(awk -F'\t' '!/^#/ && $2 == "games" { print $1 }' "$catalog") == sprawl ]] ||
  fail "Sprawl is the chooser's only game"
pass "Sprawl is the chooser's only game"
