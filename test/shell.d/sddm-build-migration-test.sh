#!/bin/bash
# A system installed with Arch's sddm moves to cuore-sddm through a
# migration, because pacman does not follow a replacement that comes from a
# repository listed after the one that still has the old name. The move keeps
# the login settings the install wrote.

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

migration="$ROOT/migrations/1797447057.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"

# pacman answers from two lists: what is installed and what the repositories
# have. sudo records what it is asked to run and never reaches a real pacman:
# the swap it stands in for does what pacman was seen to do in a virtual
# machine, sets an edited settings file aside and writes the package's own.
cat >"$tmp/bin/pacman" <<'SH'
#!/bin/bash
case "$1" in
-Q) grep -qxF "$2" "$INSTALLED" ;;
-Si) grep -qxF "$2" "$AVAILABLE" ;;
*) exit 1 ;;
esac
SH
cat >"$tmp/bin/sudo" <<'SH'
#!/bin/bash
printf '%s\n' "$*" >>"$CALLS"
case "$1" in
env)
  for name in sddm sddm-autologin; do
    file=$CUORE_SDDM_MIGRATION_ROOT/etc/pam.d/$name
    mv "$file" "$file.pacsave"
    echo "the package's own $name" >"$file"
  done
  ;;
cp | rm) "$@" ;;
*) exit 1 ;;
esac
SH
chmod +x "$tmp/bin/pacman" "$tmp/bin/sudo"
for tool in bash grep env tr cp rm mv cmp mktemp; do
  ln -s "$(command -v "$tool")" "$tmp/bin/$tool"
done

migrate() {
  : >"$tmp/calls"
  rm -rf "$tmp/root"
  mkdir -p "$tmp/root/etc/pam.d"
  echo "login without the keyring lines" >"$tmp/root/etc/pam.d/sddm"
  echo "autologin with the lockout line" >"$tmp/root/etc/pam.d/sddm-autologin"
  echo "greeter as packaged" >"$tmp/root/etc/pam.d/sddm-greeter"
  tr ' ' '\n' <<<"$1" >"$tmp/installed"
  tr ' ' '\n' <<<"$2" >"$tmp/available"
  INSTALLED="$tmp/installed" AVAILABLE="$tmp/available" CALLS="$tmp/calls" PATH="$tmp/bin" \
    CUORE_SDDM_MIGRATION_ROOT="$tmp/root" bash -euo pipefail "$migration" >/dev/null
}

migrate "sddm cuore" "sddm cuore cuore-sddm"
grep -qx 'env CUORE_UPDATE_PACMAN=1 pacman -S --needed --noconfirm --ask 4 cuore-sddm' "$tmp/calls" ||
  fail "a system with Arch's sddm is moved to Cuore's build" "$(cat "$tmp/calls")"
pass "a system with Arch's sddm is moved to Cuore's build"

[[ $(cat "$tmp/root/etc/pam.d/sddm") == "login without the keyring lines" ]] ||
  fail "the move keeps the login settings" "sddm: $(cat "$tmp/root/etc/pam.d/sddm")"
[[ $(cat "$tmp/root/etc/pam.d/sddm-autologin") == "autologin with the lockout line" ]] ||
  fail "the move keeps the login settings" "sddm-autologin: $(cat "$tmp/root/etc/pam.d/sddm-autologin")"
[[ $(cat "$tmp/root/etc/pam.d/sddm-greeter") == "greeter as packaged" ]] ||
  fail "the move keeps the login settings" "sddm-greeter changed"
leftovers=$(find "$tmp/root" -name '*.pacsave')
[[ -z $leftovers ]] || fail "the move leaves no set-aside copies" "$leftovers"
pass "the move keeps the login settings"

migrate "cuore-sddm cuore" "sddm cuore cuore-sddm"
[[ ! -s $tmp/calls ]] || fail "a system that has Cuore's build is left alone" "$(cat "$tmp/calls")"
migrate "sddm cuore" "sddm cuore"
[[ ! -s $tmp/calls ]] || fail "a system that cannot see Cuore's build keeps what it has" "$(cat "$tmp/calls")"
migrate "cuore" "sddm cuore cuore-sddm"
[[ ! -s $tmp/calls ]] || fail "a system without sddm is not given one" "$(cat "$tmp/calls")"
pass "any other system is left as it is"
