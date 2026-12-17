#!/bin/bash
# Packages that are only in the AUR are installed through the AUR (D88): upstream
# installed them with pacman from its own server, which Cuore doesn't use, so on
# Cuore those installs failed. The AUR helper comes from Cuore's repository the
# first time it's needed.

# The fake commands' bodies expand when they run, not when they're written.
# shellcheck disable=SC2016

source "$(dirname "$0")/base-test.sh"

mapfile -t aur_only < <(grep -v '^#' "$ROOT/tests/aur-only-packages.txt")
is_aur_only() { [[ " ${aur_only[*]} " == *" $1 "* ]]; }

# Every pacman install in shipped code, with its arguments: direct calls, and the
# generic installers the menu uses (which use pacman unless given --aur).
# Lines continued with a backslash are joined first, so a long package list
# counts as one call.
calls=$(cd "$ROOT" && for file in bin/* default/cuore/cuore-menu.jsonc; do
  [[ -f $file ]] && sed -e ':a' -e '/\\$/N' -e 's/\\\n//' -e 'ta' "$file"
done | grep -oE "cuore-pkg-add [^;&|)\"]*|cuore-install-(app|and-launch) [^;&|)\"]*")
bad=""
while IFS= read -r call; do
  [[ -n $call ]] || continue
  [[ $call == *" --aur "* ]] && continue
  for word in $call; do
    word=${word//\'/}
    is_aur_only "$word" && bad+="$call"$'\n'
  done
done <<<"$calls"
[[ -z $bad ]] || fail "no AUR-only package is installed with pacman" "$bad"
pass "no AUR-only package is installed with pacman"

# Nor any -git package: those build unpinned from the latest code (D103).
git_packages=$(grep -oE '[a-z0-9][a-z0-9.+_-]*-git\b' <<<"$calls" | sort -u || true)
[[ -z $git_packages ]] || fail "no Cuore command installs a -git package" "$git_packages"
pass "no Cuore command installs a -git package"

# The AUR helper sets itself up once, from Cuore's repository.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/sys"
# Only these basic tools and the fakes are on PATH: a missing fake must never
# fall through to the host's real yay, pacman or sudo.
for tool in bash env grep cat cp chmod; do
  ln -s "$(command -v "$tool")" "$tmp/sys/$tool"
done
fake() { printf '#!/bin/bash\n%s\n' "$2" >"$tmp/bin/$1" && chmod +x "$tmp/bin/$1"; }
fake sudo 'echo "sudo must not run in this test" >&2; exit 99'
fake makepkg 'echo "makepkg must not run in this test" >&2; exit 99'
fake pacman '[[ $1 == -Q ]] && grep -qx -- "${*: -1}" "$TEST_INSTALLED" 2>/dev/null'
fake cuore-pkg-add 'echo "pkg-add $*" >>"$TEST_LOG"; for p in "$@"; do echo "$p" >>"$TEST_INSTALLED"; done; [[ " $* " == *" yay "* ]] && cp "$TEST_YAY" "$TEST_BIN/yay"; true'
printf '#!/bin/bash\necho "yay $*" >>"$TEST_LOG"; for p in "$@"; do echo "$p" >>"$TEST_INSTALLED"; done\n' >"$tmp/yay-fake"
chmod +x "$tmp/yay-fake"

aur_add() {
  PATH="$tmp/bin:$ROOT/bin:$tmp/sys" TEST_LOG="$tmp/log" TEST_INSTALLED="$tmp/installed" \
    TEST_YAY="$tmp/yay-fake" TEST_BIN="$tmp/bin" bash "$ROOT/bin/cuore-pkg-aur-add" "$@"
}

: >"$tmp/installed"
aur_add localsend >/dev/null || fail "an AUR package installs on a fresh system" "$(cat "$tmp/log")"
[[ $(sed -n 1p "$tmp/log") == "pkg-add base-devel yay" ]] || fail "yay and its build tools come first, from Cuore's repository" "$(cat "$tmp/log")"
[[ $(sed -n 2p "$tmp/log") == "yay -S --noconfirm --needed -- localsend" ]] || fail "then yay builds the AUR package" "$(cat "$tmp/log")"
pass "the AUR helper sets itself up from Cuore's repository the first time"

: >"$tmp/log"
aur_add herdr >/dev/null || fail "a second AUR package installs"
[[ $(cat "$tmp/log") == "yay -S --noconfirm --needed -- herdr" ]] || fail "yay isn't installed twice" "$(cat "$tmp/log")"
pass "yay is set up once"

# The generic installers use the AUR when asked.
fake cuore-launch-floating-terminal-with-presentation 'printf "%s\n" "$1" >"$TEST_LOG"'
PATH="$tmp/bin:$tmp/sys" TEST_LOG="$tmp/presented" bash "$ROOT/bin/cuore-install-app" --aur 'LM Studio' lmstudio-bin
grep -q 'cuore-pkg-aur-add lmstudio-bin' "$tmp/presented" || fail "install-app --aur uses the AUR" "$(cat "$tmp/presented")"
PATH="$tmp/bin:$tmp/sys" TEST_LOG="$tmp/presented" bash "$ROOT/bin/cuore-install-and-launch" Vim vim vim
grep -q 'cuore-pkg-add vim' "$tmp/presented" || fail "install-and-launch uses pacman by default" "$(cat "$tmp/presented")"
pass "the generic installers use the AUR only when asked"
