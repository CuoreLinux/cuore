#!/bin/bash
# cuore choose (D91), on the real catalog, with fake package, web app, editor,
# hardware and gum commands on an isolated PATH: nothing on this machine is
# installed, removed or asked for.

# The fake commands' bodies expand when they run, not when they're written.
# shellcheck disable=SC2016

source "$(dirname "$0")/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/sys" "$tmp/home"
# Only the fakes and these basic tools are on PATH: a missing fake must never
# fall through to this machine's pacman, yay, sudo, mise or gum (CLAUDE.md).
for tool in bash env grep sed awk cat cp chmod mkdir mktemp mv rm dirname tr ln readlink date stat; do
  ln -s "$(command -v "$tool")" "$tmp/sys/$tool"
done
fake() { printf '#!/bin/bash\n%s\n' "$2" >"$tmp/bin/$1" && chmod +x "$tmp/bin/$1"; }
fake sudo 'echo "sudo must not run in this test" >&2; exit 99'

# Packages: a list file stands in for the system.
fake pacman '[[ $1 == -Qq ]] && cat "$TEST_PACKAGES"'
fake cuore-pkg-add 'echo "pkg-add $*" >>"$TEST_LOG"; [[ " $* " == *" broken "* ]] && exit 1; printf "%s\n" "$@" >>"$TEST_PACKAGES"'
fake cuore-pkg-aur-add 'echo "aur-add $*" >>"$TEST_LOG"; printf "%s\n" "$@" >>"$TEST_PACKAGES"'
fake cuore-pkg-drop 'echo "pkg-drop $*" >>"$TEST_LOG"; for p in "$@"; do grep -vx "$p" "$TEST_PACKAGES" >"$TEST_PACKAGES.new"; mv "$TEST_PACKAGES.new" "$TEST_PACKAGES"; done'
fake cuore-webapp-install 'echo "webapp-install $*" >>"$TEST_LOG"; mkdir -p "$HOME/.local/share/applications"; : >"$HOME/.local/share/applications/$1.desktop"'
fake cuore-webapp-remove 'echo "webapp-remove $*" >>"$TEST_LOG"; rm -f "$HOME/.local/share/applications/$1.desktop"'
fake cuore-install-editor-zed 'echo "install zed" >>"$TEST_LOG"; echo zed >>"$TEST_PACKAGES"'
fake cuore-install-hardware-t14s-sleep 'echo "install t14s-sleep" >>"$TEST_LOG"'
fake cuore-hw-thinkpad-t14s-gen2a '[[ -n ${TEST_T14S:-} ]]'
fake cuore-hw-keyboard-backlight 'exit 1'
fake cuore-notification-send ':'
fake cuore-firewall-refresh 'echo "firewall-refresh" >>"$TEST_LOG"'
fake gum 'echo "gum $1" >>"$TEST_LOG"; printf "%s\n" "$@" >>"$TEST_LOG.gum"; case $1 in confirm) [[ ${TEST_CONFIRM:-no} == yes ]];; choose) IFS= read -r line <"$TEST_GUM" && sed -i 1d "$TEST_GUM" && printf "%s\n" "$line" | tr "|" "\n";; esac'

# Package lists (D123): fresh by default, so the update before installing only
# runs where a test asks for it; cuore-update is a fake that records the call.
fake cuore-update 'echo "update $*" >>"$TEST_LOG"; exit "${TEST_UPDATE_STATUS:-0}"'
printf '[options]\nHoldPkg = pacman\n\n[core]\nInclude = x\n\n[extra]\nInclude = x\n' >"$tmp/pacman.conf"
mkdir -p "$tmp/sync"
touch "$tmp/sync/core.db" "$tmp/sync/extra.db"

choose() {
  : >"$tmp/log"
  HOME="$tmp/home" CUORE_PATH="$ROOT" PATH="$tmp/bin:$ROOT/bin:$tmp/sys" TEST_LOG="$tmp/log" \
    CUORE_PACMAN_CONF="$tmp/pacman.conf" CUORE_SYNC_DIR="$tmp/sync" \
    TEST_PACKAGES="$tmp/packages" TEST_GUM="$tmp/gum" "$ROOT/bin/cuore-choose" "$@"
}

# A fresh install: nothing chosen, nothing ticked.
: >"$tmp/packages"
out=$(choose --list)
[[ -z $(awk '$2 == "installed"' <<<"$out") ]] || fail "a fresh install has nothing ticked" "$(awk '$2 == "installed"' <<<"$out")"
grep -q '^firefox ' <<<"$out" || fail "the list shows every extra"
grep -q '^t14s-sleep ' <<<"$out" && fail "hardware fixes are hidden on other hardware"
pass "a fresh install lists every extra unticked and hides other hardware's fixes"

out=$(TEST_T14S=1 choose --list)
grep -q '^t14s-sleep .*Cuore$' <<<"$out" || fail "the T14s fixes are offered on a T14s" "$out"
grep -q '^keyboard-light ' <<<"$out" && fail "the keyboard light fix needs a keyboard light"
pass "hardware fixes are offered only on matching hardware"

set +e
choose --choose=t14s-sleep --dry-run >/dev/null 2>"$tmp/err"
status=$?
set -e
if ! { [[ $status == 2 ]] && grep -q "isn't offered on this computer" "$tmp/err"; }; then
  fail "another machine's fix can't be chosen" "$status $(cat "$tmp/err")"
fi
set +e
choose --choose=nonsense --dry-run >/dev/null 2>&1
status=$?
set -e
[[ $status == 2 ]] || fail "an unknown extra is a usage error"
pass "unknown extras and other hardware's fixes are refused"

# The review says what will happen, what is built here, and what is missing.
out=$(choose --choose=localsend,youtube,spotify --dry-run)
grep -q '^  + LocalSend  .*AUR, built on this computer$' <<<"$out" || fail "the review says an AUR extra is built on this computer" "$out"
grep -q '^  + Spotify .*closed source, SUPER + SHIFT + M$' <<<"$out" || fail "the review marks closed source and shows the shortcut" "$out"
grep -q "YouTube needs a Chromium-based browser" <<<"$out" || fail "the review says a web app needs a Chromium-based browser" "$out"
grep -q 'uses sudo' <<<"$out" || fail "the review says sudo will be used"
[[ ! -s $tmp/log ]] || fail "--dry-run changes nothing" "$(cat "$tmp/log")"
out=$(choose --choose=youtube,chromium --dry-run)
grep -q "needs a Chromium-based browser" <<<"$out" && fail "a chosen Chromium satisfies the web app" "$out"
out=$(choose --choose=lazydocker --dry-run)
grep -q "Lazydocker needs Docker, which isn't chosen" <<<"$out" || fail "the review names a missing extra another needs" "$out"
pass "the review shows sources, closed source, shortcuts, sudo and unmet needs, and --dry-run changes nothing"

# Applying installs each kind its own way and records the choices.
choose --choose=chromium,localsend,youtube,claude,zed --yes >"$tmp/out" || fail "applying succeeds" "$(cat "$tmp/out")"
grep -qx 'pkg-add chromium' "$tmp/log" || fail "an Arch extra installs with pacman" "$(cat "$tmp/log")"
grep -qx 'aur-add localsend-bin' "$tmp/log" || fail "an AUR extra installs from the AUR"
grep -qx 'firewall-refresh' "$tmp/log" || fail "installing LocalSend refreshes the firewall (D96)"
grep -qx 'webapp-install YouTube https://youtube.com/ ' "$tmp/log" || fail "a web app installs with the site's own icon" "$(cat "$tmp/log")"
grep -qx 'pkg-add mise' "$tmp/log" || fail "an AI tool brings mise"
[[ -x $tmp/home/.local/bin/claude ]] || fail "an AI tool gets its launcher"
grep -qx 'install zed' "$tmp/log" || fail "an extra with its own installer uses it"
[[ $(grep -v '^#' "$tmp/home/.config/cuore/choices") == $'chromium\nzed\nlocalsend\nyoutube\nclaude' ]] ||
  fail "the choices file lists what is installed" "$(cat "$tmp/home/.config/cuore/choices")"
[[ $(<"$tmp/home/.local/state/cuore/defaults/editor") == zeditor ]] || fail "the only chosen editor becomes the default"
pass "applying installs each kind of extra its own way, records the choices and sets the editor"

out=$(choose --list)
for id in chromium localsend youtube claude zed; do
  [[ $(awk -v id="$id" '$1 == id { print $2 }' <<<"$out") == installed ]] || fail "$id shows as installed afterwards" "$(
    grep "^$id " <<<"$out"
    ls -la "$tmp/home/.local/bin"
  )"
done
pass "what is installed is read back from the system"

# A second editor doesn't take over the default.
fake cuore-install-editor-helix 'echo helix >>"$TEST_PACKAGES"'
choose --choose=helix --yes >/dev/null
[[ $(<"$tmp/home/.local/state/cuore/defaults/editor") == zeditor ]] || fail "a second editor leaves the default alone"
pass "a second editor leaves the default alone"

# Removing: packages, the web app, and only Cuore's own launcher.
printf '#!/bin/bash\necho mine\n' >"$tmp/home/.local/bin/gh"
chmod +x "$tmp/home/.local/bin/gh"
set +e
choose --remove=localsend,youtube,claude,github-cli --yes >"$tmp/out"
status=$?
set -e
# The user's own gh is kept, so GitHub CLI is honestly reported as still there.
if ! { [[ $status == 1 ]] && grep -q "didn't finish.*GitHub CLI" "$tmp/out"; }; then
  fail "a launcher that isn't Cuore's is reported as not removed" "$status $(cat "$tmp/out")"
fi
grep -qx 'pkg-drop localsend-bin' "$tmp/log" || fail "an extra is removed with its packages"
grep -qx 'webapp-remove YouTube' "$tmp/log" || fail "a web app is removed"
[[ ! -e $tmp/home/.local/bin/claude ]] || fail "Cuore's own launcher is removed"
if ! { [[ -x $tmp/home/.local/bin/gh ]] && grep -q "Left .*gh alone" "$tmp/out"; }; then
  fail "a user's own command at a launcher's path is kept" "$(cat "$tmp/out")"
fi
grep -qx localsend "$tmp/home/.config/cuore/choices" && fail "the choices file drops what was removed"
pass "removing takes packages, web apps and Cuore's own launchers, and never a user's own command"

# A failure is reported, the rest still happens, and the choices stay true.
{
  grep '^#' "$ROOT/default/cuore/catalog.tsv"
  printf 'broken\tapps\tBroken\tFails to install\tNobody\tarch\topen\tbroken\t-\t-\t-\t-\t-\t-\n'
  printf 'fine\tapps\tFine\tInstalls\tSomebody\tarch\topen\tfine\t-\t-\t-\t-\t-\t-\n'
  printf 'liar\tapps\tLiar\tSays it installed\tSomebody\tarch\topen\tliar\ttrue\t-\t-\t-\t-\t-\n'
} >"$tmp/catalog"
set +e
CUORE_CATALOG="$tmp/catalog" CUORE_CHOICES="$tmp/choices" choose --choose=broken,fine,liar --yes >"$tmp/out"
status=$?
set -e
if ! { [[ $status == 1 ]] && grep -q "didn't finish.*Broken" "$tmp/out"; }; then
  fail "a failed install is reported" "$status $(cat "$tmp/out")"
fi
if ! { grep -qx fine "$tmp/choices" && ! grep -qx broken "$tmp/choices"; }; then
  fail "the choices list only what really installed" "$(cat "$tmp/choices")"
fi
grep -q "didn't finish.*Liar" "$tmp/out" || fail "an installer that reports success without installing is caught" "$(cat "$tmp/out")"
pass "a failure is reported, even one an installer hides, and the rest still installs"

# The screens: open a group, tick, review, decline, then confirm.
: >"$tmp/packages"
rm -f "$tmp/home/.local/state/cuore/defaults/editor"
cat >"$tmp/gum" <<EOF
$(printf '%-18s %2d of %-3d' Browsers 0 6)
Chromium  ·  Open-source web browser  ·  The Chromium Project|Firefox  ·  Web browser  ·  Mozilla
Review changes
Quit without changes
EOF
TEST_CONFIRM=no choose >"$tmp/out"
[[ $(grep -c '^gum confirm' "$tmp/log") == 1 ]] || fail "the screens ask before changing anything" "$(cat "$tmp/log")"
grep -q 'pkg-add\|install' "$tmp/log" && fail "declining changes nothing" "$(cat "$tmp/log")"
if ! { grep -q '^  + Chromium ' "$tmp/out" && grep -q '^  + Firefox ' "$tmp/out"; }; then
  fail "ticked extras appear in the review" "$(cat "$tmp/out")"
fi
pass "the screens tick from a group, review, and change nothing when declined"

fake cuore-install-browser 'echo "install-browser $1" >>"$TEST_LOG"; echo "$1" >>"$TEST_PACKAGES"'
cat >"$tmp/gum" <<EOF
$(printf '%-18s %2d of %-3d' Browsers 0 6)
Firefox  ·  Web browser  ·  Mozilla
Review changes
EOF
TEST_CONFIRM=yes choose >"$tmp/out"
grep -qx 'install-browser firefox' "$tmp/log" || fail "confirming installs what was ticked" "$(cat "$tmp/log") $(cat "$tmp/out")"
pass "confirming installs what was ticked"

cat >"$tmp/gum" <<EOF
Quit without changes
EOF
choose >"$tmp/out"
grep -q 'Nothing was changed' "$tmp/out" || fail "quitting says nothing changed"
pass "quitting changes nothing"

# Keyboard use (D152): a group says what Esc does, and leaving it puts the cursor
# back on that group, with the ticked names joined so gum's --selected (which
# splits on commas) still finds the line.
: >"$tmp/packages"
{
  printf '%-18s %2d of %-3d\n' Editors 0 7
  echo 'Neovim  ·  Keyboard-driven text editor in the terminal  ·  The Neovim project|Zed  ·  Fast graphical code editor  ·  Zed Industries'
  echo 'Quit without changes'
} >"$tmp/gum"
rm -f "$tmp/log.gum"
choose >"$tmp/out"
# The header only draws on a terminal, so its text is checked in the script.
grep -qF ': x ticks, enter keeps, esc drops changes"' "$ROOT/bin/cuore-choose" || fail "a group says what Esc does"
after=$(grep -A1 -x -- '--selected' "$tmp/log.gum" | tail -n 1)
[[ $after == "Editors "*"2 of 7"*"Neovim · Zed" && $after != *,* ]] ||
  fail "leaving a group puts the cursor back on it" "$after"
pass "a group says what Esc does, and the cursor comes back to it"

# On the text console the chooser sets Cuore's palette and puts it back after,
# unless the installer has already set it for all its screens (D128).
sed -n '/^brand_gum() {/,/^}/p' "$ROOT/bin/cuore-choose" >"$tmp/brand.sh"
palette_run() { # CUORE_CONSOLE_PALETTE value
  TERM=linux CUORE_CONSOLE_PALETTE=$1 /usr/bin/script -qec \
    "bash -c 'source $tmp/brand.sh; brand_gum; echo coral=\$CORAL'" /dev/null
}
out=$(palette_run "")
[[ $out == *$'\033]P1e5677a'* && $out == *coral=1* ]] || fail "on the console the chooser sets Cuore's palette" "$(cat -v <<<"$out")"
out=$(palette_run cuore)
[[ $out != *$'\033]P'* && $out != *$'\033]R'* && $out == *coral=1* ]] ||
  fail "under the installer the chooser keeps its palette" "$(cat -v <<<"$out")"
pass "the chooser sets the console palette, or keeps the installer's"

# A group with many ticked shows a short list, so the screen stays centred (D103).
printf '%s\n' nautilus sushi nautilus-python evince imv mpv mpv-mpris gnome-disk-utility libreoffice-fresh thunderbird gimp inkscape >"$tmp/packages"
echo 'Quit without changes' >"$tmp/gum"
rm -f "$tmp/log.gum"
choose >/dev/null
apps_line=$(grep '^Apps ' "$tmp/log.gum")
[[ $apps_line == *"+"*" more" && ${#apps_line} -le 80 ]] || fail "a long list of ticked apps is shortened" "$apps_line"
: >"$tmp/packages"
pass "a group with many ticked shows a short list ending in +N more"

# The installer's mode: pick, write the file, install nothing.
rm -f "$tmp/home/.local/bin/gh"
: >"$tmp/packages"
{
  printf '%-18s %2d of %-3d\n' Editors 0 7
  echo 'Neovim  ·  Keyboard-driven text editor in the terminal  ·  The Neovim project|Zed  ·  Fast graphical code editor  ·  Zed Industries'
  echo 'Review changes'
  echo 'Zed'
} >"$tmp/gum"
TEST_CONFIRM=yes choose --pick-only "$tmp/picks" >"$tmp/out"
[[ $(grep -v '^#' "$tmp/picks") == $'neovim\nzed\neditor zed' ]] || fail "picking writes the ticked extras and the default editor" "$(cat "$tmp/picks")"
grep -q 'pkg-add\|install' "$tmp/log" && fail "picking installs nothing" "$(cat "$tmp/log")"
grep -q 'during installation' "$tmp/out" || fail "the review says when picks are installed" "$(cat "$tmp/out")"
pass "picking for the installer writes the choices and installs nothing"

echo foot >"$tmp/packages"
choose --pick-only "$tmp/with-terminal" --choose=zed --yes >/dev/null
[[ $(grep -v '^#' "$tmp/with-terminal") == $'zed\nfoot\neditor zed' ]] || fail "what the installer already put on is ticked" "$(cat "$tmp/with-terminal")"
: >"$tmp/packages"
pass "what the installer already put on (the terminal) shows ticked"

# The ISO's installer picks on the live system (D120): what is installed there
# doesn't count, and --installed names what the new system will already have.
printf '%s\n' neovim zed >"$tmp/packages"
choose --pick-only "$tmp/fresh" --fresh --installed=foot --choose=kitty --yes >/dev/null
[[ $(grep -v '^#' "$tmp/fresh") == $'foot\nkitty' ]] ||
  fail "picking fresh ignores what the live system has and ticks what --installed names" "$(cat "$tmp/fresh")"
status=0
choose --fresh --list >/dev/null 2>&1 || status=$?
((status == 2)) || fail "--fresh only goes with --pick-only"
: >"$tmp/packages"
pass "picking for a system not yet installed starts from nothing but the terminal"

echo 'Skip: install no extras' >"$tmp/gum"
choose --pick-only "$tmp/none" >"$tmp/out"
if ! { [[ ! -e $tmp/none ]] && grep -q 'No extras chosen' "$tmp/out"; }; then
  fail "skipping chooses nothing" "$(cat "$tmp/out")"
fi
pass "skipping during installation chooses nothing"

# The installer then applies the file, with the editor it names.
rm -f "$tmp/home/.local/state/cuore/defaults/editor"
choose --from "$tmp/picks" --yes >"$tmp/out"
if ! { grep -qx 'pkg-add neovim' "$tmp/log" && grep -qx 'install zed' "$tmp/log"; }; then
  fail "the installer installs the picks" "$(cat "$tmp/log")"
fi
[[ $(<"$tmp/home/.local/state/cuore/defaults/editor") == zeditor ]] || fail "the picked default editor is set" "$(cat "$tmp/out")"
pass "the picks are installed with the chosen default editor"

# AI tools get Cuore's agent skills where they read them (D98).
: >"$tmp/packages"
rm -rf "$tmp/home/.claude" "$tmp/home/.pi" "$tmp/home/.local/bin"
mkdir -p "$tmp/home/.claude/skills/mine"
out=$(choose --choose=claude,pi,omp --dry-run)
grep -q "Claude Code gets Cuore's agent skills in ~/.claude/skills" <<<"$out" || fail "the review says where skills go" "$out"
choose --choose=claude,pi,omp --yes >/dev/null
[[ $(readlink "$tmp/home/.claude/skills/cuore") == "$ROOT/default/agents/skills/cuore" ]] || fail "Claude Code gets Cuore's skills"
[[ -L $tmp/home/.pi/agent/skills/diagnose-crash ]] || fail "Pi gets Cuore's skills"
choose --remove=pi --yes >/dev/null
[[ -L $tmp/home/.pi/agent/skills/cuore ]] || fail "skills stay while another tool (Oh My Pi) reads that folder"
choose --remove=claude,omp --yes >/dev/null
[[ ! -e $tmp/home/.claude/skills/cuore && ! -e $tmp/home/.pi/agent/skills/cuore ]] || fail "skills go with the last tool that reads them"
[[ -d $tmp/home/.claude/skills/mine ]] || fail "the user's own skills are never touched"
pass "AI tools get Cuore's skills, which go with the last tool that reads them, and the user's own stay"

# A chosen browser is offered as the default; mail links go to a mail app if free.
fake cuore-default-browser 'if (($#)); then echo "default-browser $1" >>"$TEST_LOG"; else cat "$HOME/browser" 2>/dev/null; fi'
fake cuore-install-browser 'case $1 in zen) echo zen-browser-bin ;; *) echo "$1" ;; esac >>"$TEST_PACKAGES"'
fake xdg-mime 'if [[ $1 == query ]]; then cat "$HOME/mailto" 2>/dev/null; else echo "xdg-mime $*" >>"$TEST_LOG"; fi'
out=$(choose --choose=firefox,thunderbird --dry-run)
grep -q '^Default browser: Firefox$' <<<"$out" || fail "the review offers the browser as the default" "$out"
grep -q '^Mail links open in Thunderbird' <<<"$out" || fail "the review says mail links will open in the mail app" "$out"
choose --choose=firefox,thunderbird --yes >/dev/null
grep -qx 'default-browser firefox' "$tmp/log" || fail "the chosen browser becomes the default" "$(cat "$tmp/log")"
grep -qx 'xdg-mime default org.mozilla.Thunderbird.desktop x-scheme-handler/mailto' "$tmp/log" || fail "the mail app handles mail links" "$(cat "$tmp/log")"
echo firefox >"$tmp/home/browser"
echo other.desktop >"$tmp/home/mailto"
choose --remove=thunderbird --yes >/dev/null
choose --choose=zen,thunderbird --yes >/dev/null
grep -q 'default-browser' "$tmp/log" && fail "a second browser doesn't take over the default" "$(cat "$tmp/log")"
grep -q 'xdg-mime default' "$tmp/log" && fail "mail links already handled stay as they are" "$(cat "$tmp/log")"
pass "a chosen browser and mail app become the defaults only when nothing else is"

# A test can't run as root, so this checks the guard is there.
grep -qF '((EUID != 0)) || die "$(_ "run cuore choose as yourself' "$ROOT/bin/cuore-choose" || fail "cuore choose refuses to run as root"
pass "cuore choose refuses to run as root"

# Package lists missing or more than a day old (D123): the whole system is
# updated first, with Cuore's update and its snapshot, never a partial upgrade.
: >"$tmp/packages"
rm -f "$tmp/sync/extra.db"
out=$(choose --choose=helix --yes)
grep -q 'updates the system first' <<<"$out" || fail "the review says the system is updated first" "$out"
[[ $(head -n 1 "$tmp/log") == "update -y" ]] || fail "the update runs before anything is installed" "$(cat "$tmp/log")"
grep -qx helix "$tmp/packages" || fail "the extra is installed after the update" "$(cat "$tmp/log")"
touch "$tmp/sync/extra.db"
: >"$tmp/packages"
touch -d '3 days ago' "$tmp/sync/core.db"
choose --choose=helix --yes >/dev/null
grep -qx 'update -y' "$tmp/log" || fail "lists more than a day old count as stale"
touch "$tmp/sync/core.db"
pass "with package lists missing or old, the system is updated first"

: >"$tmp/packages"
rm -f "$tmp/sync/extra.db"
status=0
TEST_UPDATE_STATUS=1 choose --choose=helix --yes >"$tmp/out" || status=$?
((status == 1)) || fail "a failed update fails the change"
grep -qx helix "$tmp/packages" && fail "nothing is installed after a failed update" "$(cat "$tmp/log")"
grep -q "update didn't finish" "$tmp/out" || fail "a failed update says so" "$(cat "$tmp/out")"
pass "a failed update installs nothing and says so"

: >"$tmp/packages"
CUORE_INSTALLING=1 choose --choose=helix --yes >/dev/null
grep -q '^update' "$tmp/log" && fail "installers sync the lists themselves: no update during an install"
choose --choose=claude-web --yes >/dev/null 2>&1 || true
grep -q '^update' "$tmp/log" && fail "a web app needs no package lists" "$(cat "$tmp/log")"
touch "$tmp/sync/extra.db"
: >"$tmp/packages"
choose --choose=helix --yes >/dev/null
grep -q '^update' "$tmp/log" && fail "fresh lists need no update"
pass "no update during an install, for web apps, or with fresh lists"

# The same through the screens: the review there is printed in a subshell, and
# the first VM run updated nothing, because the decision made there was lost.
: >"$tmp/packages"
rm -f "$tmp/sync/extra.db"
cat >"$tmp/gum" <<GUM
$(printf '%-18s %2d of %-3d' Browsers 0 6)
Firefox  ·  Web browser  ·  Mozilla
Review changes
GUM
TEST_CONFIRM=yes choose >"$tmp/out"
grep -q 'updates the system first' "$tmp/out" || fail "the screens' review says the system is updated first" "$(cat "$tmp/out")"
grep -qx 'update -y' "$tmp/log" || fail "through the screens, the system is updated" "$(cat "$tmp/log")"
order=$(grep -E '^==> (Updating|Installing)' "$tmp/out" | tr '\n' '|')
[[ $order == "==> Updating the system first|==> Installing Firefox|" ]] ||
  fail "through the screens, the update comes before the install" "$order"
grep -qx firefox "$tmp/packages" || fail "through the screens, the extra is installed after the update"
touch "$tmp/sync/extra.db"
pass "through the screens too, the system is updated before installing"
