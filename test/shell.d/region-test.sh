#!/bin/bash
# Language and region (D114): the formats list the installer and the menu show,
# the region each keyboard starts on, and cuore-region-set, which changes only
# the format categories in /etc/locale.conf.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

i18n=/usr/share/i18n
[[ -r $i18n/SUPPORTED ]] || fail "glibc's list of locales is readable" "$i18n/SUPPORTED"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

source "$ROOT/install/provisioning/setup-form.sh"

# The list

regions=$(cuore_region_list)
grep -qxF 'Swedish (Sweden)|sv_SE.UTF-8' <<<"$regions" || fail "regions are named by language and territory"
grep -qxF 'Serbian Latin (Serbia)|sr_RS@latin' <<<"$regions" || fail "a variant names its modifier"
grep -qxF 'Kyrgyz (Kyrgyzstan)|ky_KG' <<<"$regions" || fail "UTF-8 locales without .UTF-8 in their name are listed"
! grep -qE '^[^|]*,' <<<"$regions" || fail "no label has a comma (gum's --selected splits on them)"
! grep -qE '\|(C\.UTF-8|eo)$' <<<"$regions" || fail "locales with no territory are left out"
[[ -z $(cut -d'|' -f1 <<<"$regions" | sort | uniq -d) ]] || fail "every label is unique"
[[ $(cut -d'|' -f1 <<<"$regions") == "$(cut -d'|' -f1 <<<"$regions" | LC_ALL=C sort)" ]] || fail "the list is sorted by label"
supported=$(awk '$2 == "UTF-8" { print $1 }' "$i18n/SUPPORTED" | sort)
comm -13 <(printf '%s\n' "$supported") <(cut -d'|' -f2 <<<"$regions" | sort) | grep -q . &&
  fail "every listed region is a UTF-8 locale glibc supports"
(($(wc -l <<<"$regions") > 300)) || fail "every UTF-8 region is listed" "$(wc -l <<<"$regions") regions"
pass "the formats list has every UTF-8 region by name, without commas"

# The region each keyboard starts on

while IFS='|' read -r keymap region; do
  grep -q "|$keymap\$" <<<"$CUORE_KEYBOARD_LAYOUTS" || fail "the region table only names keyboards the form offers" "$keymap"
  grep -qxF "$region" <<<"$supported" || fail "every keyboard's region is a UTF-8 locale glibc supports" "$keymap -> $region"
done <<<"$CUORE_KEYBOARD_REGIONS"
unmapped=$(printf '%s\n' "$CUORE_KEYBOARD_LAYOUTS" | cut -d'|' -f2 | while read -r keymap; do
  grep -q "^$keymap|" <<<"$CUORE_KEYBOARD_REGIONS" || echo "$keymap"
done | sort -u | tr '\n' ' ')
[[ $unmapped == "azerty be-latin1 la-latin1 " ]] ||
  fail "only keyboards that fit several regions or none start on the default" "unmapped: $unmapped"
[[ $(cuore_region_for_keyboard sv-latin1) == sv_SE.UTF-8 ]] || fail "a Swedish keyboard starts on Sweden"
[[ $(cuore_region_for_keyboard be-latin1) == en_US.UTF-8 ]] || fail "an ambiguous keyboard starts on English (United States)"
[[ $(cuore_region_for_keyboard "") == en_US.UTF-8 ]] || fail "no keyboard starts on English (United States)"
pass "each keyboard starts on its region, or on English (United States)"

# The prompt: a fake gum records what it was shown and answers as scripted.

mkdir -p "$tmp/bin"
cat >"$tmp/bin/gum" <<'EOF'
#!/bin/bash
printf '%s\n' "$*" >>"$GUM_ARGS"
cat >"$GUM_STDIN"
printf '%s\n' "$GUM_ANSWER"
exit "${GUM_STATUS:-0}"
EOF
chmod +x "$tmp/bin/gum"

prompt() {
  local keyboard=$1 answer=$2 status=${3:-0} start=${4:-} formats="" formats_label="" result
  : >"$tmp/gum-args"
  PATH="$tmp/bin:$PATH" GUM_ARGS="$tmp/gum-args" GUM_STDIN="$tmp/gum-stdin" GUM_ANSWER="$answer" GUM_STATUS="$status" \
    cuore_prompt_formats ${start:+"$start"} && result=0 || result=$?
  printf '%s|%s|%s\n' "$result" "$formats" "$formats_label"
}

[[ $(prompt sv-latin1 "Swedish (Sweden)") == "0|sv_SE.UTF-8|Swedish (Sweden)" ]] ||
  fail "choosing a region sets the formats and their label"
[[ $(head -n 2 "$tmp/gum-stdin") == $'Swedish (Sweden)\nAmerican English (United States)' ]] ||
  fail "the keyboard's region comes first, then English (United States)" "$(head -n 3 "$tmp/gum-stdin")"
(($(grep -cxF 'Swedish (Sweden)' "$tmp/gum-stdin") == 1)) || fail "the first region isn't listed twice"
(($(wc -l <"$tmp/gum-stdin") == $(wc -l <<<"$regions"))) || fail "every region is offered"
grep -qF 'filter --no-fuzzy --no-fuzzy-sort' "$tmp/gum-args" || fail "typing filters the regions and keeps their order"
grep -qF 'Formats for dates, numbers and paper' "$tmp/gum-args" || fail "the screen says what it sets"
prompt us "American English (United States)" >/dev/null
[[ $(head -n 2 "$tmp/gum-stdin" | tail -n 1) != "American English (United States)" ]] ||
  fail "English (United States) isn't listed twice for a US keyboard"
[[ $(prompt us "German (Germany)" 0 de_CH.UTF-8 | cut -d'|' -f2) == de_DE.UTF-8 ]] || fail "any region can be chosen"
[[ $(head -n 1 "$tmp/gum-stdin") == "Swiss High German (Switzerland)" ]] || fail "a region given to the prompt comes first"
[[ $(prompt us "" 1 | cut -d'|' -f1) == 1 ]] || fail "Esc reports back (1)"
pass "the prompt offers the suggested region first and every other one after"

# cuore-region-set, on a throwaway root with a fake locale-gen on an isolated PATH.

root=$tmp/root
safe_path=$tmp/safe-bin
mkdir -p "$root/etc" "$root/usr/share/i18n" "$safe_path"
cp "$i18n/SUPPORTED" "$root/usr/share/i18n/SUPPORTED"
for tool in bash awk sed grep mktemp chmod mv rm tr tail touch cat; do
  ln -s "$(command -v "$tool")" "$safe_path/$tool"
done
cat >"$safe_path/locale-gen" <<EOF
#!/bin/bash
echo ran >>"$tmp/locale-gen.log"
EOF
cat >"$safe_path/sudo" <<'EOF'
#!/bin/bash
echo "sudo must not run in this test" >&2
exit 99
EOF
chmod +x "$safe_path/locale-gen" "$safe_path/sudo"

region_set() {
  CUORE_REGION_ROOT=$root PATH=$safe_path "$ROOT/bin/cuore-region-set" "$@"
}

printf '%s\n' '#en_GB.UTF-8 UTF-8' 'en_US.UTF-8 UTF-8' '#sv_SE.UTF-8 UTF-8  ' '#sv_SE ISO-8859-1' >"$root/etc/locale.gen"
printf '%s\n' 'LANG=en_US.UTF-8' 'LC_COLLATE=C' >"$root/etc/locale.conf"

region_set sv_SE.UTF-8 >/dev/null || fail "setting a region succeeds"
grep -qxF 'sv_SE.UTF-8 UTF-8' "$root/etc/locale.gen" || fail "the region is generated"
grep -qxF '#sv_SE ISO-8859-1' "$root/etc/locale.gen" || fail "other lines of locale.gen are left alone"
grep -qxF 'en_US.UTF-8 UTF-8' "$root/etc/locale.gen" || fail "the language's locale stays generated"
grep -qxF 'LANG=en_US.UTF-8' "$root/etc/locale.conf" || fail "the language stays"
grep -qxF 'LC_COLLATE=C' "$root/etc/locale.conf" || fail "categories that aren't formats stay"
for category in LC_TIME LC_NUMERIC LC_MONETARY LC_PAPER LC_MEASUREMENT LC_ADDRESS LC_TELEPHONE LC_NAME; do
  grep -qxF "$category=sv_SE.UTF-8" "$root/etc/locale.conf" || fail "$category follows the region"
done
! grep -qE '^LC_(MESSAGES|CTYPE)=' "$root/etc/locale.conf" || fail "messages and characters stay with the language"
[[ $(stat -c %a "$root/etc/locale.conf") == 644 ]] || fail "locale.conf stays readable by everyone"
[[ $(wc -l <"$tmp/locale-gen.log") == 1 ]] || fail "the locales are generated"
[[ $(region_set --show) == sv_SE.UTF-8 ]] || fail "--show prints the region in use"
pass "setting a region generates it and points only the format categories at it"

region_set de_DE.UTF-8 >/dev/null
(($(grep -c '^LC_TIME=' "$root/etc/locale.conf") == 1)) || fail "changing the region again leaves one line per category"
grep -qxF 'LC_PAPER=de_DE.UTF-8' "$root/etc/locale.conf" || fail "changing the region again replaces it"
grep -qxF 'de_DE.UTF-8 UTF-8' "$root/etc/locale.gen" || fail "a region missing from locale.gen is added"
region_set de_DE.UTF-8 >/dev/null
(($(grep -c '^de_DE.UTF-8 UTF-8' "$root/etc/locale.gen") == 1)) || fail "setting the same region twice adds nothing"
region_set en_US.UTF-8 >/dev/null
! grep -qE '^LC_(TIME|PAPER)=' "$root/etc/locale.conf" || fail "the language's own region needs no format lines"
[[ $(region_set --show) == en_US.UTF-8 ]] || fail "--show falls back to the language"
pass "changing the region replaces the format lines, and the language's own region removes them"

rm "$root/etc/locale.conf"
region_set fr_FR.UTF-8 >/dev/null
grep -qxF 'LANG=en_US.UTF-8' "$root/etc/locale.conf" || fail "with no locale.conf the language is English"
pass "a system without locale.conf gets English with the region's formats"

before=$(cat "$root/etc/locale.conf" "$root/etc/locale.gen")
region_set xx_XX.UTF-8 >/dev/null 2>&1 && fail "an unknown locale is refused"
region_set sv_SE >/dev/null 2>&1 && fail "a locale that isn't UTF-8 is refused"
status=0
region_set >/dev/null 2>&1 || status=$?
((status == 2)) || fail "no argument is a usage error (2)"
status=0
region_set --bogus >/dev/null 2>&1 || status=$?
((status == 2)) || fail "an unknown option is a usage error (2)"
[[ $(cat "$root/etc/locale.conf" "$root/etc/locale.gen") == "$before" ]] || fail "a refused region changes nothing"
if ((EUID != 0)); then
  status=0
  PATH=$safe_path "$ROOT/bin/cuore-region-set" sv_SE.UTF-8 >/dev/null 2>&1 || status=$?
  ((status == 1)) || fail "without root and without a test root it refuses"
fi
pass "unknown regions, wrong arguments and missing root are refused"

# Setup > Language and Region

menu=$ROOT/default/cuore/cuore-menu.jsonc
grep -qF '"setup.region": {"icon":"󰗊","label":"Language and Region","action":"cuore-launch-floating-terminal-with-presentation cuore-menu-region"}' "$menu" ||
  fail "Setup has Language and Region"
[[ -x $ROOT/bin/cuore-menu-region ]] || fail "the menu's command exists"

menu_bin=$tmp/menu-bin
mkdir -p "$menu_bin"
cp "$tmp/bin/gum" "$menu_bin/gum"
cat >"$menu_bin/cuore-region-set" <<'EOF'
#!/bin/bash
[[ $1 == --show ]] && { echo sv_SE.UTF-8; exit 0; }
echo "unexpected: $*" >&2
exit 99
EOF
cat >"$menu_bin/sudo" <<EOF
#!/bin/bash
printf '%s\n' "\$*" >>"$tmp/sudo.log"
EOF
chmod +x "$menu_bin"/*
run_menu() {
  : >"$tmp/sudo.log"
  CUORE_PATH=$ROOT PATH="$menu_bin:$PATH" GUM_ARGS="$tmp/gum-args" GUM_STDIN="$tmp/gum-stdin" GUM_ANSWER="$1" \
    "$ROOT/bin/cuore-menu-region"
}

output=$(run_menu "German (Germany)")
[[ $(head -n 1 "$tmp/gum-stdin") == "Swedish (Sweden)" ]] || fail "the menu starts on the region in use"
[[ $(cat "$tmp/sudo.log") == "cuore-region-set de_DE.UTF-8" ]] || fail "the menu sets the chosen region with sudo"
grep -qF 'needs your password (sudo)' <<<"$output" || fail "the menu says it needs sudo first"
run_menu "Swedish (Sweden)" >/dev/null
[[ ! -s $tmp/sudo.log ]] || fail "choosing the region in use asks for nothing"
pass "Setup > Language and Region starts on the region in use and sets the new one with sudo"
