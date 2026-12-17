#!/bin/bash
# The screensaver's first animation must be laid out for the final
# window size. The window is resized twice on its way to fullscreen (80x24,
# the floating size, the screen); starting on the first resize drew the first
# animation into the corner.

source "$(dirname "$0")/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"

# stty: 80x24 three times, an in-between size twice, then the final size.
cat >"$tmp/bin/stty" <<'SH'
#!/bin/bash
n=$(cat "$FAKE_DIR/calls" 2>/dev/null || echo 0)
echo $((n + 1)) >"$FAKE_DIR/calls"
if ((n < 3)); then
  echo "24 80"
elif ((n < 5)); then
  echo "30 100"
else
  echo "${FAKE_FINAL:-51 192}"
fi
SH
# The animation records the size it would have measured.
cat >"$tmp/bin/cuore-heartbeat" <<'SH'
#!/bin/bash
stty size >>"$FAKE_DIR/started-at"
SH
printf '#!/bin/bash\nexit 0\n' >"$tmp/bin/hyprctl"
printf '#!/bin/bash\nexit 0\n' >"$tmp/bin/pgrep"
printf '#!/bin/bash\nexit 0\n' >"$tmp/bin/pkill"
printf '#!/bin/bash\necho /dev/pts/99\n' >"$tmp/bin/tty"
chmod +x "$tmp/bin/"*

run_screensaver() {
  rm -f "$tmp/calls" "$tmp/started-at"
  # A key on stdin ends the screensaver once the first animation has started.
  FAKE_DIR="$tmp" PATH="$tmp/bin:$PATH" timeout 20 "$ROOT/bin/cuore-screensaver" <<<"x" >/dev/null 2>&1
}

run_screensaver || fail "the screensaver starts and ends on a key"
[[ $(head -1 "$tmp/started-at") == "51 192" ]] ||
  fail "the first animation starts at the final size" "started at: $(head -1 "$tmp/started-at")"
pass "the first animation waits for the last resize"

# A terminal that really is 80x24 must not hang: the two-second limit applies.
start=$SECONDS
FAKE_FINAL="24 80" run_screensaver || fail "an 80x24 terminal still starts"
((SECONDS - start <= 5)) || fail "an 80x24 terminal starts within the limit" "took $((SECONDS - start))s"
[[ -s "$tmp/started-at" ]] || fail "an 80x24 terminal still starts"
pass "a terminal that stays 80x24 starts after the limit"
