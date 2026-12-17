#!/bin/bash
# Literal $ text is written into fake commands on purpose.
# shellcheck disable=SC2016

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

# Browsers are choices (D75): switching theme without a browser asks for nothing.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home"
printf '#!/bin/bash\n[[ -e "%s/installed-$1" ]]\n' "$tmp" >"$tmp/bin/cuore-cmd-present"
printf '#!/bin/bash\necho called >>"%s/policy"\n' "$tmp" >"$tmp/bin/cuore-theme-set-browser-policy"
chmod +x "$tmp/bin/"*

run() { HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$tmp/bin:$PATH" bash "$ROOT/bin/cuore-theme-set-browser" >/dev/null 2>&1 || true; }

run
[[ ! -e $tmp/policy ]] || fail "no browser policy is written without a browser"
pass "no browser policy is written without a browser"

touch "$tmp/installed-chromium"
run
[[ -e $tmp/policy ]] || fail "the browser policy is written when Chromium is installed"
pass "the browser policy is written when Chromium is installed"
