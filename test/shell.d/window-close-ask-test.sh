#!/bin/bash
# The close key asks first for the apps the user chose, and closes
# every other window at once.

source "$(dirname "$0")/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/config"

cat >"$tmp/bin/hyprctl" <<'SH'
#!/bin/bash
case $1 in
  activewindow) printf '{"address":"0xabc123","class":"%s"}\n' "$FAKE_CLASS" ;;
  clients) printf '[{"class":"chromium"},{"class":"foot"},{"class":"foot"}]\n' ;;
  dispatch) echo "$2" >>"$FAKE_DIR/dispatch.log" ;;
esac
SH
# Answers one line of $FAKE_DIR/answers per call; an empty line is Escape.
cat >"$tmp/bin/cuore-menu-select" <<'SH'
#!/bin/bash
printf '%s\n' "$*" >>"$FAKE_DIR/menu.log"
answer=$(sed -n 1p "$FAKE_DIR/answers" 2>/dev/null)
sed -i 1d "$FAKE_DIR/answers" 2>/dev/null
[[ -n $answer ]] || exit 1
printf '%s\n' "$answer"
SH
chmod +x "$tmp/bin/hyprctl" "$tmp/bin/cuore-menu-select"

close() {
  FAKE_DIR="$tmp" FAKE_CLASS="${CLASS:-foot}" XDG_CONFIG_HOME="$tmp/config" PATH="$tmp/bin:$PATH" \
    "$ROOT/bin/cuore-hyprland-window-close" "$@"
}
reset() {
  : >"$tmp/dispatch.log"
  : >"$tmp/menu.log"
  : >"$tmp/answers"
}
list="$tmp/config/cuore/close-ask"

reset
CLASS=chromium close
[[ $(cat "$tmp/dispatch.log") == 'hl.dsp.window.close()' ]] || fail "with nothing chosen the window closes at once" "$(cat "$tmp/dispatch.log")"
[[ ! -s "$tmp/menu.log" ]] || fail "with nothing chosen nothing is asked"
pass "with no app chosen the close key closes at once"

close add chromium
close add chromium
[[ $(cat "$list") == chromium ]] || fail "an app is listed once" "$(cat "$list")"
close is chromium || fail "a listed app is reported"
close is foot && fail "an unlisted app is not reported"

reset
CLASS=foot close
[[ $(cat "$tmp/dispatch.log") == 'hl.dsp.window.close({ window = "address:0xabc123" })' ]] ||
  fail "another app closes at once" "$(cat "$tmp/dispatch.log")"
[[ ! -s "$tmp/menu.log" ]] || fail "another app is not asked about"
pass "an app that was not chosen closes at once"

reset
echo Cancel >"$tmp/answers"
CLASS=chromium close
grep -q '^Close chromium? Close Cancel$' "$tmp/menu.log" || fail "a chosen app is asked about" "$(cat "$tmp/menu.log")"
[[ ! -s "$tmp/dispatch.log" ]] || fail "Cancel keeps the window" "$(cat "$tmp/dispatch.log")"

reset
CLASS=chromium close
[[ ! -s "$tmp/dispatch.log" ]] || fail "Escape keeps the window" "$(cat "$tmp/dispatch.log")"

reset
echo Close >"$tmp/answers"
CLASS=chromium close
[[ $(cat "$tmp/dispatch.log") == 'hl.dsp.window.close({ window = "address:0xabc123" })' ]] ||
  fail "Close closes the window that was asked about" "$(cat "$tmp/dispatch.log")"
pass "a chosen app asks first: Cancel and Escape keep it and Close closes it"

# The picker offers the open apps and the chosen ones, and a pick switches one.
reset
printf 'foot\nchromium\nDone\n' >"$tmp/answers"
close choose
[[ $(cat "$list") == foot ]] || fail "the picker ticks one app and unticks another" "$(cat "$list" 2>/dev/null)"
(($(wc -l <"$tmp/menu.log") == 3)) || fail "the picker comes back after each pick until Done"
first=$(sed -n 1p "$tmp/menu.log")
[[ $first == *chromium* && $first == *foot* ]] || fail "the picker lists the open apps" "$first"
close remove foot
[[ ! -e $list ]] || fail "removing the last app removes the list"
pass "the picker ticks and unticks apps and the list survives"

close add $'bad\nname' 2>/dev/null && fail "a name of two lines is refused"
close nonsense 2>/dev/null
(($? == 2)) || fail "an unknown word is a usage error"
pass "malformed input is refused"

grep -q '^o.bind("SUPER + W", "Close window", "cuore-hyprland-window-close")$' "$ROOT/default/hypr/bindings/tiling.lua" ||
  fail "Super + W runs the command"
grep -q '"setup.closeask".*cuore-hyprland-window-close choose' "$ROOT/default/cuore/cuore-menu.jsonc" ||
  fail "the Setup menu opens the picker"
pass "the close key and the Setup menu use the command"
