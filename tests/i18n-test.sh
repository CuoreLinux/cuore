#!/bin/bash
# Translatable text (D153): the chooser and the setup form pass every message they
# show through _/_f or cuore_t/cuore_tf, and po/cuore.pot lists them all. A line
# that shows English on purpose (a command it prints, a comment it writes into a
# file) says so with "# untranslated: <why>".

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
failures=0

pass() { printf 'ok - %s\n' "$1"; }
fail() {
  printf 'not ok - %s\n%s\n' "$1" "${2:-}" >&2
  failures=$((failures + 1))
}

# Plain English given straight to something that shows it.
untranslated=$(
  python3 - "$ROOT/bin/cuore-choose" "$ROOT/install/provisioning/setup-form.sh" <<'PY'
import re, sys
shows = re.compile(r'\b(say|die|screen|notice|center_line|abort)\s|--(header|placeholder|prompt|affirmative|negative|title)[= ]|\bgum (confirm|style)\b')
literal = re.compile(r'"((?:[^"\\]|\\.)*)"')
expansion = re.compile(r'\$\{[^}]*\}|\$[A-Za-z_][A-Za-z0-9_]*|\$\(\(.*?\)\)')
for path in sys.argv[1:]:
    for number, line in enumerate(open(path), 1):
        if line.lstrip().startswith('#') or '# untranslated:' in line or not shows.search(line):
            continue
        for match in literal.finditer(line):
            text = match.group(1)
            start = match.start()
            # Inside $(_ "..."), $(_f "..."), $(cuore_t "...") or $(cuore_tf "...").
            if re.search(r'\$\((_|_f|cuore_t|cuore_tf) $', line[:start]):
                continue
            words = expansion.sub('', text)
            if '$(' in text or not re.search(r'[A-Za-z]{2,}', words):
                continue
            if ' ' in words.strip() or words.strip()[-1:] in '.?!:' or words[:1].isupper():
                print(f'{path}:{number}: {line.strip()}')
PY
)
[[ -z $untranslated ]] || fail "every message the chooser and the setup form show can be translated" "$untranslated"
[[ -n $untranslated ]] || pass "every message the chooser and the setup form show can be translated"

if command -v xgettext >/dev/null; then
  if "$ROOT/tools/po-update" --check >/dev/null 2>"${TMPDIR:-/tmp}/po-check.$$"; then
    pass "po/cuore.pot lists every message"
  else
    fail "po/cuore.pot lists every message (run tools/po-update)" "$(cat "${TMPDIR:-/tmp}/po-check.$$")"
  fi
  rm -f "${TMPDIR:-/tmp}/po-check.$$"
else
  printf 'skip - xgettext is missing; po/cuore.pot not checked\n'
fi

# With a translation in place, the chooser speaks it: a throwaway catalog for a
# made-up language proves the lookup reaches gettext with the cuore domain.
# gettext ignores LANGUAGE in the C locale, so this needs a real one.
if command -v msgfmt >/dev/null && command -v gettext >/dev/null && locale -a 2>/dev/null | grep -qix 'en_US.utf8'; then
  tmp=$(mktemp -d)
  mkdir -p "$tmp/xx/LC_MESSAGES"
  printf 'msgid ""\nmsgstr "Content-Type: text/plain; charset=UTF-8\\n"\n\nmsgid "Nothing to change."\nmsgstr "Niente da cambiare."\n' >"$tmp/xx.po"
  msgfmt -o "$tmp/xx/LC_MESSAGES/cuore.mo" "$tmp/xx.po"
  got=$(LANGUAGE=xx LC_ALL=en_US.UTF-8 CUORE_LOCALE_DIR="$tmp" PATH="$ROOT/bin:$PATH" bash -c '
    eval "$(sed -n "/^export TEXTDOMAIN=cuore/,/^}$/p;/^_f() {/,/^}$/p" "$1")"
    _ "Nothing to change."' _ "$ROOT/bin/cuore-choose")
  rm -rf "$tmp"
  [[ $got == "Niente da cambiare." ]] || fail "a translation reaches the chooser" "$got"
  [[ $got != "Niente da cambiare." ]] || pass "a translation reaches the chooser"
fi

((failures == 0)) || exit 1
