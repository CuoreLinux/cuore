#!/bin/bash
# Theme, text and pointer size at install (D147): the setup form's lists and
# prompts, and the user setup and first-login steps that apply what was picked.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
calls="$tmp/calls"

# Every command the steps call is faked; each records its arguments.
for command in cuore-theme-set cuore-theme-set-pi cuore-display-cursor-size cuore-display-text-size cuore-theme-set-gnome; do
  printf '#!/bin/bash\necho "%s $*" >>"%s"\n' "$command" "$calls" >"$tmp/bin/$command"
done
chmod +x "$tmp/bin/"*

source "$ROOT/install/provisioning/setup-form.sh"

# The list: every theme once, Cuore first, then the two high-contrast themes.
list=$(cuore_theme_list "$ROOT/themes")
themes=$(find "$ROOT/themes" -mindepth 1 -maxdepth 1 -type d | wc -l)
[[ $(wc -l <<<"$list") -eq $themes ]] || fail "the installer lists every theme"
[[ $(sed -n 1p <<<"$list") == "cuore|Cuore - dark" ]] || fail "Cuore, the default, comes first" "$(sed -n 1p <<<"$list")"
[[ $(sed -n 2,3p <<<"$list" | cut -d'|' -f1 | tr '\n' ' ') == "high-contrast-dark high-contrast-light " ]] ||
  fail "the high-contrast themes come next"
grep -qx 'terracotta|Terracotta - dark' <<<"$list" || fail "a theme says whether it is light or dark"
grep -qx 'high-contrast-light|High Contrast Light' <<<"$list" || fail "a name that says light or dark isn't repeated"
[[ -z $(cut -d'|' -f2 <<<"$list" | sort | uniq -d) ]] || fail "every label is unique"
pass "the installer lists every theme, Cuore first, then high contrast"

# The prompts, with gum answering as a person would.
# Each gum call runs in a subshell, so the next answer's place is kept in a file.
answer_file="$tmp/answer"
gum() {
  cat >/dev/null
  local n
  n=$(cat "$answer_file")
  printf '%s\n' "${GUM_ANSWERS[n]}"
  echo $((n + 1)) >"$answer_file"
}
answers() { GUM_ANSWERS=("$@") && echo 0 >"$answer_file"; }
answers "Laguna - dark"
cuore_prompt_theme "$ROOT/themes"
[[ $theme == laguna && $theme_label == Laguna ]] || fail "picking a theme sets it" "$theme $theme_label"
answers "Larger" "Large"
cuore_prompt_sizes
[[ "$text_size $text_size_label $pointer_size $pointer_size_label" == "16 Larger 32 Large" ]] ||
  fail "picking sizes sets them" "$text_size $text_size_label $pointer_size $pointer_size_label"
gum() {
  cat >/dev/null
  return 1
}
status=0
cuore_prompt_sizes || status=$?
((status == CUORE_FORM_BACK)) || fail "Esc on the sizes screen goes back" "$status"
unset -f gum
pass "the theme and size prompts set what was picked, and Esc goes back"

# The sizes match the display panel's stops and presets.
panel="$ROOT/shell/plugins/panels/monitor/Panel.qml"
while IFS='|' read -r size _; do
  grep -qE "textSizeStops: \[.*\b$size\b" "$panel" || fail "text size $size is a stop on the display panel"
done <<<"$CUORE_TEXT_SIZES"
[[ $(cut -d'|' -f1 <<<"$CUORE_POINTER_SIZES" | tr '\n' ' ') == "24 32 48 " ]] ||
  fail "the installer offers pointer sizes 24, 32 and 48"
grep -qF 'pointerSizes: [24, 32, 48]' "$panel" || fail "the display panel offers the same pointer sizes"
pass "the installer's sizes are the display panel's"

# User setup and first login, in a throwaway HOME.
setup() { # look-file-content script
  local home="$tmp/home-$RANDOM"
  mkdir -p "$home/.local/state/cuore"
  [[ -z $1 ]] || printf '%s\n' "$1" >"$home/.local/state/cuore/install-look"
  : >"$calls"
  HOME="$home" CUORE_PATH="$ROOT" CUORE_SETUP_CONTEXT=chroot PATH="$tmp/bin:$PATH" bash "$ROOT/$2"
}

setup $'theme=notte\ntext_size=16\npointer_size=32' install/user/theme.sh
grep -qx "cuore-theme-set notte" "$calls" || fail "the picked theme is set" "$(cat "$calls")"
setup "" install/user/theme.sh
grep -qx "cuore-theme-set cuore" "$calls" || fail "without a pick, Cuore is set" "$(cat "$calls")"
setup "theme=../../etc" install/user/theme.sh
grep -qx "cuore-theme-set cuore" "$calls" || fail "a theme that doesn't exist falls back to Cuore" "$(cat "$calls")"
pass "user setup sets the picked theme, else Cuore"

setup $'theme=cuore\ntext_size=16\npointer_size=32' install/user/sizes.sh
grep -qx "cuore-display-cursor-size 32" "$calls" || fail "the picked pointer size is set at install" "$(cat "$calls")"
setup $'pointer_size=24' install/user/sizes.sh
[[ ! -s $calls ]] || fail "the default pointer size changes nothing"
setup $'text_size=16' install/user/first-run/text-size.sh
grep -qx "cuore-display-text-size 16" "$calls" || fail "the picked text size is set at first login" "$(cat "$calls")"
setup $'text_size=12' install/user/first-run/text-size.sh
[[ ! -s $calls ]] || fail "the default text size changes nothing"
pass "the picked sizes are applied, the defaults change nothing"

setup "" install/user/first-run/gnome-theme.sh
grep -q "^cuore-theme-set-gnome" "$calls" || fail "GTK apps follow the theme at first login" "$(cat "$calls")"
pass "GTK apps follow the theme at first login, light or dark"

# The line is matched as written, $CUORE_INSTALL and all.
# shellcheck disable=SC2016
grep -qx 'run_logged "$CUORE_INSTALL/user/sizes.sh"' "$ROOT/install/user/all.sh" || fail "user setup runs sizes.sh"
grep -qF 'install/user/first-run/text-size.sh' "$ROOT/bin/cuore-provision-first-run" || fail "first login runs text-size.sh"
pass "user setup and first login run the steps"
