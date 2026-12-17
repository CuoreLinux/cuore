#!/bin/bash
# A reminder must come when its time is up. systemd's default timer
# accuracy is a minute, so the timer has to ask for a tighter one.

source "$(dirname "$0")/base-test.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/run"

cat >"$tmp/bin/systemd-run" <<'SH'
#!/bin/bash
printf '%s\n' "$@" >"$FAKE_DIR/systemd-run.args"
SH
for name in cuore-notification-send cuore-shell; do
  printf '#!/bin/bash\nexit 0\n' >"$tmp/bin/$name"
done
printf '#!/bin/bash\necho "[]"\n' >"$tmp/bin/systemctl"
chmod +x "$tmp/bin/"*

FAKE_DIR="$tmp" XDG_RUNTIME_DIR="$tmp/run" PATH="$tmp/bin:$PATH" "$ROOT/bin/cuore-reminder" 1 "Tea" >/dev/null 2>&1 ||
  fail "a one-minute reminder is set"
[[ -s "$tmp/systemd-run.args" ]] || fail "a one-minute reminder starts a timer"
grep -qx -- '--on-active=1m' "$tmp/systemd-run.args" || fail "the timer runs after one minute" "$(cat "$tmp/systemd-run.args")"
grep -qxE -- '--timer-property=AccuracySec=(1s|[0-9]+ms)' "$tmp/systemd-run.args" ||
  fail "the timer asks for an accuracy of a second or better" "$(cat "$tmp/systemd-run.args")"
pass "a reminder's timer is accurate to the second"

# Every other timer Cuore starts this way must say how accurate it needs to be.
loose=$(cd "$ROOT" && grep -rnE 'systemd-run .*--on-(active|calendar|boot|unit-active)' bin install default 2>/dev/null |
  grep -v -- 'AccuracySec=' || true)
[[ -z $loose ]] || fail "every systemd-run timer sets its accuracy" "$loose"
pass "every systemd-run timer sets its accuracy"
