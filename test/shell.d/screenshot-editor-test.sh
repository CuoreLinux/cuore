#!/bin/bash
# Satty is the screenshot editor (D127): every way into the editor goes through
# cuore-capture-edit, which runs Satty with upstream's old flags, and the
# third-party editor it replaced is gone from what Cuore ships.

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failures=0

pass() { printf 'ok - %s\n' "$1"; }
fail() {
  printf 'not ok - %s\n' "$1"
  failures=$((failures + 1))
}
# check LABEL COMMAND...: passes when the command succeeds.
check() {
  local label=$1
  shift
  if "$@"; then pass "$label"; else fail "$label"; fi
}
has() { grep -qF -- "$2" "$ROOT/$1"; }

# A fake satty on a PATH of fakes only, so nothing real runs.
mkdir -p "$tmp/bin"
cat >"$tmp/bin/satty" <<'SH'
#!/bin/bash
printf '%s\n' "$@" >"$SATTY_OUT"
SH
chmod +x "$tmp/bin/satty"

SATTY_OUT=$tmp/args PATH="$tmp/bin:/usr/bin" "$ROOT/bin/cuore-capture-edit" "$tmp/shot one.png"
expected="--filename
$tmp/shot one.png
--output-filename
$tmp/shot one.png
--actions-on-enter
save-to-clipboard
--save-after-copy
--copy-command
wl-copy --type image/png"
check "the editor opens the image in Satty, saving back to it and copying on Return" \
  test "$(<"$tmp/args")" == "$expected"

status=0
PATH="$tmp/bin:/usr/bin" "$ROOT/bin/cuore-capture-edit" 2>/dev/null || status=$?
check "the editor without an image is a usage error" test "$status" -eq 2

check "the base installs satty" grep -qx satty "$ROOT/install/cuore-base.packages"
# shellcheck disable=SC2016 # the shell code below is matched, not run
{
  check "the screenshot command edits with it by default" \
    has bin/cuore-capture-screenshot 'SCREENSHOT_EDITOR="${CUORE_SCREENSHOT_EDITOR:-cuore-capture-edit}"'
  check "the clipboard opens images in it" has bin/cuore-clipboard-open 'exec cuore-capture-edit "$path"'
  check "the image viewer edits in it" \
    has config/imv/config '<Ctrl+e> = exec cuore-capture-edit "$imv_current_file" & ; quit'
}
check "its window floats" has default/hypr/apps/system.lua 'o.window("com.gabm.satty", { float = true })'
check "its window is centred" has default/hypr/apps/system.lua 'o.window("com.gabm.satty", { center = true })'

# Only the decisions, the migration that swaps it for Satty, and this test may
# name the editor Satty replaced.
old="ten""saku"
mapfile -t named < <(cd "$ROOT" && git ls-files -z | xargs -0 grep -lis "$old" |
  grep -vxE 'DECISIONS.md|migrations/1791292495.sh|test/shell.d/screenshot-editor-test.sh' || true)
if ((${#named[@]} == 0)); then
  pass "nothing else names the editor it replaced"
else
  fail "nothing else names the editor it replaced"
  printf '  %s\n' "${named[@]}"
fi

migration=$(<"$ROOT/migrations/1791292495.sh")
check "existing systems get satty" grep -qx "cuore-pkg-add satty" <<<"$migration"
check "existing systems lose the old editor" grep -qx "cuore-pkg-drop $old" <<<"$migration"

((failures == 0)) || {
  echo "$failures failed" >&2
  exit 1
}
echo "all screenshot editor tests passed"
