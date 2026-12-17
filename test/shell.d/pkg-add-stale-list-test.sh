#!/bin/bash
# When an install fails because the mirror no longer has a file,
# cuore-pkg-add says that the package list is out of date and what to run.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fakes="$tmp/bin"
mkdir -p "$fakes"

# Only fakes and a few basic tools on PATH: a missing fake must not reach the
# real pacman or sudo of the machine running the test.
for tool in bash cat grep tee mktemp rm env sleep; do
  ln -s "$(command -v "$tool")" "$fakes/$tool"
done
cat >"$fakes/cuore-pkg-missing" <<'FAKE'
#!/bin/bash
exit 0
FAKE
cat >"$fakes/sudo" <<'FAKE'
#!/bin/bash
exec "$@"
FAKE
cat >"$fakes/pacman" <<'FAKE'
#!/bin/bash
[[ $1 == -Q ]] && exit "${INSTALLED:-0}"
case $PACMAN in
gone)
  echo "error: failed retrieving file 'wildmidi-0.5.0-1-x86_64.pkg.tar.zst' from geo.mirror.pkgbuild.com : The requested URL returned error: 404" >&2
  echo "error: failed to commit transaction (failed to retrieve some files)" >&2
  exit 1
  ;;
other)
  echo "error: target not found: nosuchpackage" >&2
  exit 1
  ;;
esac
FAKE
chmod +x "$fakes"/cuore-pkg-missing "$fakes"/sudo "$fakes"/pacman

add() { PACMAN=$1 PATH="$fakes" "$ROOT/bin/cuore-pkg-add" wildmidi 2>"$tmp/err"; }

status=0
add gone || status=$?
[[ $status == 1 ]] || fail "a failed install still fails" "$status"
grep -q "error: failed retrieving file 'wildmidi" "$tmp/err" || fail "pacman's own error is still shown" "$(cat "$tmp/err")"
grep -q "Your package list is out of date. Run 'cuore update' first" "$tmp/err" ||
  fail "a file the mirror no longer has is explained" "$(cat "$tmp/err")"
pass "a 404 on a package file says the package list is out of date"

status=0
add other || status=$?
[[ $status == 1 ]] || fail "another failure still fails" "$status"
! grep -q 'out of date' "$tmp/err" || fail "another failure gets no such hint" "$(cat "$tmp/err")"
pass "other failures are left as pacman reports them"

add ok || fail "a working install succeeds"
[[ ! -s $tmp/err ]] || fail "a working install says nothing on the error stream" "$(cat "$tmp/err")"
pass "a working install is unchanged"
