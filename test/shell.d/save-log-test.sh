#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
mkdir -p "$TMPDIR/bin" "$TMPDIR/out"

# Fakes: no fastfetch, a journal with one line, and a curl that records any call.
printf '#!/bin/bash\nexit 1\n' >"$TMPDIR/bin/cuore-cmd-present"
printf '#!/bin/bash\necho "boot line from the journal"\n' >"$TMPDIR/bin/journalctl"
printf '#!/bin/bash\necho "$*" >> "%s/curl-called"\n' "$TMPDIR" >"$TMPDIR/bin/curl"
chmod +x "$TMPDIR/bin/"*

output=$(PATH="$TMPDIR/bin:$PATH" CUORE_LOG_DIR="$TMPDIR/out" "$ROOT/bin/cuore-save-log" this-boot)

saved="$TMPDIR/out/cuore-this-boot-log.txt"
[[ -f $saved ]] || fail "save-log writes the log to a file" "$output"
grep -qx "boot line from the journal" "$saved" || fail "the saved log holds the journal"
grep -q "SYSTEM INFORMATION" "$saved" || fail "the saved log starts with system information"
[[ $output == *"Log saved to $saved"* ]] || fail "save-log says where the log is" "$output"
[[ ! -e $TMPDIR/curl-called ]] || fail "save-log uploads nothing" "$(cat "$TMPDIR/curl-called")"
pass "save-log saves the log locally and uploads nothing"

if PATH="$TMPDIR/bin:$PATH" CUORE_LOG_DIR="$TMPDIR/out" "$ROOT/bin/cuore-save-log" bogus >/dev/null; then
  fail "an unknown log type is an error"
fi
pass "an unknown log type is an error"

uploads=$(grep -rnE 'curl[^|]*(-F |--form|-T |--upload-file)' "$ROOT/bin" "$ROOT/install" "$ROOT/shell" || true)
[[ -z $uploads ]] || fail "no command uploads files" "$uploads"
pass "no command uploads files"
