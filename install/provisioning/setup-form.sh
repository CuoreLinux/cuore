# The setup form: every question Cuore asks a human to describe their machine
# — keyboard, account, hostname, timezone — plus the rules those answers are
# checked against. The ISO's configurator sources it from this package, so the
# questions always match the system being installed.
#
# Every prompt reports one of three statuses:
#
#   0    field is set, move on
#   1    Esc — unwind to the start of the form
#   130  Ctrl+C — a side channel for the caller (the installer uses it to
#        toggle encryption)
#
# gum is the reason those two are the whole vocabulary: Esc and Ctrl+C are the
# only keys any gum widget exits on, and Ctrl+C arrives as a byte in raw mode,
# so it never reaches the shell as SIGINT. Act on the status, never on a trap.
#
# Callers supply `notice <message> <seconds>` for validation feedback, and set
# the variables these prompts write: keyboard, keyboard_label, formats,
# formats_label, terminal, terminal_label, theme, theme_label, text_size, text_size_label,
# pointer_size, pointer_size_label, username, password, password_confirmation, full_name,
# email_address, hostname, timezone.

CUORE_FORM_BACK=1
CUORE_FORM_SIGNAL=130

# Translatable text (D153), always from the cuore catalog: the ISO's installer
# sources this file and keeps its own messages in a catalog of its own, so these
# helpers have names of their own. Without gettext or a translation, the English
# is used as it is.
cuore_t() {
  if command -v gettext >/dev/null 2>&1; then
    TEXTDOMAINDIR=${CUORE_LOCALE_DIR:-/usr/share/locale} gettext -d cuore -- "$1"
  else
    printf '%s' "$1"
  fi
}
# Never called: messages built from data above (a theme's mode, the size names)
# listed once so tools/po-update finds them.
_cuore_form_messages() {
  cuore_t "dark"
  cuore_t "light"
  cuore_t "Default"
  cuore_t "Large"
  cuore_t "Larger"
  cuore_t "Largest"
}
cuore_tf() {
  local format
  format=$(cuore_t "$1")
  shift
  # The format is the message itself, translated.
  # shellcheck disable=SC2059
  printf "$format" "$@"
}

# The English layouts lead, then everything else alphabetically. gum choose
# paginates in --height-sized pages and jumps to the page holding --selected,
# so an alphabetical English (US) landed deep enough to sit alone at the edge
# of a page of layouts nobody scanning for it reads. Up here the default and
# its variants are the first thing on screen no matter how the list grows.
CUORE_KEYBOARD_LAYOUTS=$'English (US)|us
English (UK)|uk
English (US, Dvorak)|dvorak
English (US, Colemak)|colemak
Azerbaijani|azerty
Belarusian|by
Belgian|be-latin1
Bulgarian|bg-cp1251
Croatian|croat
Czech|cz
Danish|dk-latin1
Dutch|nl
Estonian|et
Finnish|fi
French|fr
French (Canada)|cf
French (Switzerland)|fr_CH
Georgian|ge
German|de
German (Switzerland)|de_CH-latin1
Greek|gr
Hebrew|il
Hungarian|hu
Icelandic|is-latin1
Irish|ie
Italian|it
Japanese|jp106
Kazakh|kazakh
Kyrgyz|kyrgyz
Lao|la-latin1
Latvian|lv
Lithuanian|lt
Macedonian|mk-utf
Norwegian|no-latin1
Polish|pl
Portuguese|pt-latin1
Portuguese (Brazil)|br-abnt2
Romanian|ro
Russian|ru
Serbian|sr-latin
Slovak|sk-qwertz
Slovenian|slovene
Spanish|es
Spanish (Latin American)|la-latin1
Swedish|sv-latin1
Tajik|tj_alt-UTF8
Turkish|trq
Ukrainian|ua'

# The region whose formats (dates, numbers, paper) the formats list starts on
# for each keyboard above, as glibc names it in /usr/share/i18n/SUPPORTED.
# Layouts that fit several regions (Belgian, Latin American Spanish) or none
# (azerty) aren't listed, and start on English (United States).
CUORE_KEYBOARD_REGIONS=$'us|en_US.UTF-8
uk|en_GB.UTF-8
dvorak|en_US.UTF-8
colemak|en_US.UTF-8
by|be_BY.UTF-8
bg-cp1251|bg_BG.UTF-8
croat|hr_HR.UTF-8
cz|cs_CZ.UTF-8
dk-latin1|da_DK.UTF-8
nl|nl_NL.UTF-8
et|et_EE.UTF-8
fi|fi_FI.UTF-8
fr|fr_FR.UTF-8
cf|fr_CA.UTF-8
fr_CH|fr_CH.UTF-8
ge|ka_GE.UTF-8
de|de_DE.UTF-8
de_CH-latin1|de_CH.UTF-8
gr|el_GR.UTF-8
il|he_IL.UTF-8
hu|hu_HU.UTF-8
is-latin1|is_IS.UTF-8
ie|en_IE.UTF-8
it|it_IT.UTF-8
jp106|ja_JP.UTF-8
kazakh|kk_KZ.UTF-8
kyrgyz|ky_KG
lv|lv_LV.UTF-8
lt|lt_LT.UTF-8
mk-utf|mk_MK.UTF-8
no-latin1|nb_NO.UTF-8
pl|pl_PL.UTF-8
pt-latin1|pt_PT.UTF-8
br-abnt2|pt_BR.UTF-8
ro|ro_RO.UTF-8
ru|ru_RU.UTF-8
sr-latin|sr_RS@latin
sk-qwertz|sk_SK.UTF-8
slovene|sl_SI.UTF-8
es|es_ES.UTF-8
sv-latin1|sv_SE.UTF-8
tj_alt-UTF8|tg_TJ.UTF-8
trq|tr_TR.UTF-8
ua|uk_UA.UTF-8'
CUORE_REGION_DEFAULT='en_US.UTF-8'

CUORE_USERNAME_PATTERN='^[a-z_][a-z0-9_-]*[$]?$'
CUORE_RESERVED_USERNAMES='^(root|bin|daemon|mail|ftp|http|nobody|dbus|systemd-coredump|systemd-network|systemd-oom|systemd-journal-remote|systemd-resolve|systemd-timesync|tss|uuidd|alpm|git|avahi|cups|cups-browsed|lp|_talkd|polkitd|rtkit|qemu|brltty|gluster|rpc|libvirt-qemu|pcscd|nvidia-persistenced|sddm)$'
CUORE_HOSTNAME_PATTERN='^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$'
CUORE_HOSTNAME_DEFAULT='cuore'

# The installer's target has no accounts yet, so any name is free.
cuore_username_taken() { return 1; }

# `x=$(gum ...) && status=0 || status=$?` rather than a bare assignment followed
# by `status=$?`: one caller runs under `set -e`, where a cancelled prompt is a
# failing assignment that would kill the script before the status is read.

cuore_prompt_keyboard() {
  local choice status
  choice=$(printf '%s\n' "$CUORE_KEYBOARD_LAYOUTS" | cut -d'|' -f1 |
    gum choose --height 10 --selected "English (US)" --header "$(cuore_t "Select keyboard layout")") && status=0 || status=$? # untranslated: a layout name
  ((status == 0)) || return $status

  keyboard_label="$choice"
  keyboard=$(printf '%s\n' "$CUORE_KEYBOARD_LAYOUTS" | awk -F'|' -v c="$choice" '$1==c{print $2; exit}')
}

cuore_prompt_username() {
  local status
  while true; do
    username=$(gum input --placeholder "$(cuore_t "Alphanumeric without spaces (like alex)")" --prompt "$(cuore_t "Username> ")") && status=0 || status=$?
    ((status == 0)) || return $status

    if [[ "$username" =~ $CUORE_USERNAME_PATTERN ]]; then
      if [[ "$username" =~ $CUORE_RESERVED_USERNAMES ]]; then
        notice "$(cuore_t "Username is reserved for system")" 1
      elif cuore_username_taken "$username"; then
        notice "$(cuore_t "That username already exists on this machine")" 1
      else
        return 0
      fi
    else
      notice "$(cuore_t "Username must be alphanumeric with no spaces")" 1
    fi
  done
}

# The one password is the user's, root's and, when the disk is encrypted, the
# disk's. A short one is guessed quickly from a stolen disk, so every install
# asks for at least this many characters.
CUORE_PASSWORD_MIN_LENGTH=8

cuore_prompt_password() {
  local status
  while true; do
    password=$(gum input --placeholder "$(cuore_tf "At least %s characters. Used for user + root, and disk encryption when enabled" "$CUORE_PASSWORD_MIN_LENGTH")" --password --prompt "$(cuore_t "Password> ")") && status=0 || status=$?
    ((status == 0)) || return $status
    # Blank and short are said at once, before the password is typed a second
    # time, and long enough to read.
    if [[ -z "$password" ]]; then
      notice "$(cuore_t "Your password can't be blank!")" 2
      continue
    elif ((${#password} < CUORE_PASSWORD_MIN_LENGTH)); then
      notice "$(cuore_tf "Your password needs at least %s characters." "$CUORE_PASSWORD_MIN_LENGTH")" 2
      continue
    fi

    password_confirmation=$(gum input --placeholder "$(cuore_t "Must match the password you just typed")" --password --prompt "$(cuore_t "Confirm> ")") && status=0 || status=$?
    ((status == 0)) || return $status

    if [[ "$password" != "$password_confirmation" ]]; then
      notice "$(cuore_t "Passwords didn't match!")" 2
    else
      return 0
    fi
  done
}

# Both fields are skippable with Return, so an empty value is a real answer and
# only Esc/Ctrl+C end the prompt early.
cuore_prompt_identity() {
  local status
  full_name=$(gum input --placeholder "$(cuore_t "Used for git authentication (hit return to skip)")" --prompt "$(cuore_t "Full name> ")") && status=0 || status=$?
  ((status == 0)) || return $status
  email_address=$(gum input --placeholder "$(cuore_t "Used for git authentication (hit return to skip)")" --prompt "$(cuore_t "Email address> ")") && status=0 || status=$?
  return $status
}

cuore_prompt_hostname() {
  local status
  while true; do
    hostname=$(gum input --placeholder "$(cuore_tf "Letters, digits, and dashes (or return for '%s')" "$CUORE_HOSTNAME_DEFAULT")" --prompt "$(cuore_t "Computer name> ")") && status=0 || status=$?
    ((status == 0)) || return $status

    if [[ -z $hostname ]]; then
      hostname="$CUORE_HOSTNAME_DEFAULT"
      return 0
    elif [[ "$hostname" =~ $CUORE_HOSTNAME_PATTERN ]]; then
      return 0
    else
      notice "$(cuore_t "The computer name must be 1-63 letters, digits, or dashes, and cannot start or end with a dash")" 1
    fi
  done
}

# A fresh machine often hasn't joined a network yet, so the geo guess fails
# often; guard it or a `set -e` caller dies before the filter fallback.
cuore_prompt_timezone() {
  local guess status
  guess=$(tzupdate -p 2>/dev/null) || guess=""

  if [[ -n $guess ]]; then
    timezone=$(timedatectl list-timezones | gum choose --height 10 --selected "$guess" --header "$(cuore_t "Time zone")") && status=0 || status=$?
  else
    timezone=$(timedatectl list-timezones | gum filter --height 10 --header "$(cuore_t "Time zone")") && status=0 || status=$?
  fi
  ((status == 0)) || return $status

  [[ -n $timezone ]] || timezone="UTC"
}

# Formats: every UTF-8 region glibc supports, one "Label|locale" line each,
# sorted by label, e.g. "Swedish (Sweden)|sv_SE.UTF-8". The label is glibc's own
# language and territory names; a variant adds its modifier ("Serbian Latin
# (Serbia)"). Labels have no commas, which gum's --selected would split on.
# Locales with no territory (C, Esperanto, Syriac, Toki Pona) aren't regions
# and are left out.
cuore_region_list() {
  local i18n=${CUORE_I18N_DIR:-/usr/share/i18n}
  awk -v dir="$i18n/locales" '
    $2 != "UTF-8" { next }
    {
      name = $1; base = name; sub(/\.UTF-8/, "", base)
      modifier = ""
      if (index(base, "@")) modifier = substr(base, index(base, "@") + 1)
      language = ""; territory = ""; file = dir "/" base
      while ((getline line < file) > 0) {
        if (line ~ /^language[ \t]+"/) { sub(/^language[ \t]+"/, "", line); sub(/".*$/, "", line); language = line }
        if (line ~ /^territory[ \t]+"/) { sub(/^territory[ \t]+"/, "", line); sub(/".*$/, "", line); territory = line }
        if (language != "" && territory != "") break
      }
      close(file)
      if (language == "" || territory == "") next
      if (modifier != "") language = language " " toupper(substr(modifier, 1, 1)) substr(modifier, 2)
      label = language " (" territory ")"
      gsub(/,/, "", label)
      print label "|" name
    }
  ' "$i18n/SUPPORTED" | LC_ALL=C sort -t'|' -k1,1
}

# The region the formats list starts on for a keymap.
cuore_region_for_keyboard() {
  local region
  region=$(printf '%s\n' "$CUORE_KEYBOARD_REGIONS" | awk -F'|' -v k="$1" '$1==k{print $2; exit}')
  printf '%s\n' "${region:-$CUORE_REGION_DEFAULT}"
}

# Formats for dates, numbers and paper. Only the formats: the language stays
# English (D114). The region given (or else the one that goes with the chosen
# keyboard) comes first, so Return accepts it, then English (United States),
# then every other region. Typing filters the list from the start of words and
# keeps this order: fuzzy ranking put "Lower Sorbian (Germany)" above "German
# (Germany)" for "germany".
cuore_prompt_formats() {
  local regions suggested status choice
  regions=$(cuore_region_list)
  suggested=${1:-$(cuore_region_for_keyboard "${keyboard:-}")}
  choice=$(
    {
      printf '%s\n' "$regions" | awk -F'|' -v r="$suggested" '$2==r'
      printf '%s\n' "$regions" | awk -F'|' -v r="$suggested" -v d="$CUORE_REGION_DEFAULT" '$2==d && $2!=r'
      printf '%s\n' "$regions" | awk -F'|' -v r="$suggested" -v d="$CUORE_REGION_DEFAULT" '$2!=r && $2!=d'
    } | cut -d'|' -f1 |
      gum filter --no-fuzzy --no-fuzzy-sort --height 10 --header "$(cuore_t "Formats for dates, numbers and paper")" --placeholder "$(cuore_t "Type to search regions...")"
  ) && status=0 || status=$?
  ((status == 0)) || return $status

  formats=$(printf '%s\n' "$regions" | awk -F'|' -v c="$choice" '$1==c{print $2; exit}')
  [[ -n $formats ]] || formats=$CUORE_REGION_DEFAULT
  formats_label=$(printf '%s\n' "$regions" | awk -F'|' -v r="$formats" '$2==r{print $1; exit}')
}

# The terminals the installer offers, as the catalog describes them
# (default/cuore/catalog.tsv, group terminals): "package|name|description|maker".
# Alphabetical and on equal terms; install.sh takes the same four.
CUORE_TERMINALS=$'alacritty|Alacritty|Fast terminal|The Alacritty project
foot|foot|Small and fast terminal for Wayland|The foot project
ghostty|Ghostty|Terminal with many features|The Ghostty project
kitty|Kitty|Terminal drawn with the graphics card|Kovid Goyal'

# The terminal Cuore opens with Super + Return (D118). None is marked: the
# cursor starts on the first, and nothing is chosen until Return.
cuore_prompt_terminal() {
  local choice status
  # The descriptions are the catalog's, translated with it.
  choice=$(while IFS='|' read -r _ name description maker; do
    printf '%s - %s (%s)\n' "$name" "$(cuore_t "$description")" "$maker"
  done <<<"$CUORE_TERMINALS" |
    gum choose --height 6 --header "$(cuore_t "Terminal")") && status=0 || status=$?
  ((status == 0)) || return $status

  terminal=$(printf '%s\n' "$CUORE_TERMINALS" | awk -F'|' -v c="${choice%% - *}" '$2==c{print $1; exit}')
  terminal_label=${choice%% - *}
  [[ -n $terminal ]]
}


# The themes in DIR (Cuore's themes folder) as "slug|label", label "Name - dark" or
# "Name - light" from each colors.toml, or just the name when it says so (D147). Cuore, the default, leads, then the
# two high-contrast themes, then every other theme alphabetically.
cuore_theme_list() {
  local dir=$1 path slug name mode
  for path in "$dir"/*/colors.toml; do
    [[ -f $path ]] || continue
    slug=$(basename "$(dirname "$path")")
    name=$(sed -E 's/(^|-)([a-z])/\1\u\2/g; s/-/ /g' <<<"$slug")
    mode=$(sed -nE 's/^mode = "(dark|light)"$/\1/p' "$path")
    if [[ $name == *" Dark" || $name == *" Light" ]]; then
      printf '%s|%s\n' "$slug" "$name"
    else
      printf '%s|%s - %s\n' "$slug" "$name" "$(cuore_t "${mode:-dark}")"
    fi
  done | awk -F'|' '
    $1 == "cuore" { first = $0; next }
    $1 ~ /^high-contrast-/ { high[$1] = $0; next }
    { rest[++n] = $0 }
    END {
      if (first != "") print first
      if ("high-contrast-dark" in high) print high["high-contrast-dark"]
      if ("high-contrast-light" in high) print high["high-contrast-light"]
      for (i = 1; i <= n; i++) print rest[i]
    }'
}

# The theme the desktop starts with (D147). Cuore is marked; typing filters.
cuore_prompt_theme() {
  local list choice status
  list=$(cuore_theme_list "$1")
  [[ -n $list ]] || return 1
  choice=$(printf '%s\n' "$list" | cut -d'|' -f2 |
    gum filter --no-fuzzy --no-fuzzy-sort --height 10 --header "$(cuore_t "Theme")" --placeholder "$(cuore_t "Type to search themes...")") && status=0 || status=$?
  ((status == 0)) || return $status

  theme=$(printf '%s\n' "$list" | awk -F'|' -v c="$choice" '$2==c{print $1; exit}')
  theme_label=$(sed -E 's/(^|-)([a-z])/\1\u\2/g; s/-/ /g' <<<"$theme")
  [[ -n $theme ]]
}

# Text and pointer sizes (D147): the display panel's text-size stops and pointer
# presets, so the installer and the panel always agree. "value|label".
CUORE_TEXT_SIZES=$'12|Default
14|Large
16|Larger
20|Largest'
CUORE_POINTER_SIZES=$'24|Default
32|Large
48|Larger'

# cuore_pick_size LIST HEADER: picks from a "value|label" list, labels translated,
# Default marked; prints "value|label".
cuore_pick_size() {
  local list=$1 header=$2 value label labels=() values=() choice status i
  while IFS='|' read -r value label; do
    values+=("$value")
    labels+=("$(cuore_t "$label")")
  done <<<"$list"
  choice=$(printf '%s\n' "${labels[@]}" |
    gum choose --height $((${#labels[@]} + 1)) --selected "${labels[0]}" --header "$header") && status=0 || status=$?
  ((status == 0)) || return $status
  for i in "${!labels[@]}"; do
    [[ ${labels[i]} == "$choice" ]] && printf '%s|%s\n' "${values[i]}" "$choice" && return 0
  done
  return 1
}

cuore_prompt_sizes() {
  local picked status
  picked=$(cuore_pick_size "$CUORE_TEXT_SIZES" "$(cuore_t "Text size")") && status=0 || status=$?
  ((status == 0)) || return $status
  text_size=${picked%%|*} text_size_label=${picked#*|}

  picked=$(cuore_pick_size "$CUORE_POINTER_SIZES" "$(cuore_t "Pointer size")") && status=0 || status=$?
  ((status == 0)) || return $status
  pointer_size=${picked%%|*} pointer_size_label=${picked#*|}
  [[ -n $text_size && -n $pointer_size ]]
}
