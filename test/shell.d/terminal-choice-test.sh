#!/bin/bash
# The terminal screen (D118): the four terminals as the catalog describes them,
# on equal terms, none picked for the user.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

source "$ROOT/install/provisioning/setup-form.sh"

catalog=$(awk -F'\t' '$2 == "terminals" { print $1 "|" $3 "|" $4 "|" $5 }' "$ROOT/default/cuore/catalog.tsv" | sort)
[[ $(printf '%s\n' "$CUORE_TERMINALS" | sort) == "$catalog" ]] ||
  fail "the terminals match the catalog's names, descriptions and makers" "$catalog"
installer=$(sed -n 's/^TERMINALS=(\(.*\))$/\1/p' "$ROOT/install.sh" | tr ' ' '\n' | sort)
[[ $(printf '%s\n' "$CUORE_TERMINALS" | cut -d'|' -f1 | sort) == "$installer" ]] ||
  fail "the terminals are the ones install.sh takes"
names=$(printf '%s\n' "$CUORE_TERMINALS" | cut -d'|' -f2)
[[ $names == "$(sort -f <<<"$names")" ]] || fail "the terminals are listed alphabetically"
! printf '%s\n' "$CUORE_TERMINALS" | grep -q ',' || fail "no comma in the list (gum splits on them)"
pass "the terminal list matches the catalog and install.sh, alphabetically"

mkdir -p "$tmp/bin"
cat >"$tmp/bin/gum" <<'GUM'
#!/bin/bash
printf '%s\n' "$*" >"$GUM_ARGS"
cat >"$GUM_STDIN"
printf '%s\n' "$GUM_ANSWER"
exit "${GUM_STATUS:-0}"
GUM
chmod +x "$tmp/bin/gum"

prompt() {
  local answer=$1 status=${2:-0} terminal="" terminal_label="" result
  PATH="$tmp/bin:$PATH" GUM_ARGS="$tmp/args" GUM_STDIN="$tmp/stdin" GUM_ANSWER="$answer" GUM_STATUS="$status" \
    cuore_prompt_terminal && result=0 || result=$?
  printf '%s|%s|%s\n' "$result" "$terminal" "$terminal_label"
}

[[ $(prompt "Ghostty - Terminal with many features (The Ghostty project)") == "0|ghostty|Ghostty" ]] ||
  fail "choosing a terminal sets its package and name"
[[ $(prompt "foot - Small and fast terminal for Wayland (The foot project)") == "0|foot|foot" ]] ||
  fail "foot's lower-case name is found"
[[ $(head -n 1 "$tmp/stdin") == "Alacritty - Fast terminal (The Alacritty project)" ]] ||
  fail "each terminal is shown with what it is and who makes it"
(($(wc -l <"$tmp/stdin") == 4)) || fail "all four terminals are offered"
! grep -qF -- '--selected' "$tmp/args" || fail "no terminal is picked for the user"
[[ $(prompt "" 1 | cut -d'|' -f1) == 1 ]] || fail "Esc reports back (1)"
pass "the prompt offers all four, picks none, and sets the chosen one"
