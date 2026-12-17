#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

# A lock that blanked the panel before a sleep left it dark after the resume
# until a key was pressed (D199): opening the lid is no input Hyprland lights
# the panel for. The lid handler and the lock service's sleep watch light it.

lid_open="$ROOT/bin/cuore-system-lid-open"
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

# closed: exit status of cuore-hw-laptop-closed. reply: what `lock wake` prints;
# "down" makes the shell unreachable.
setup_scenario() {
  scenario_dir="$tmpdir/$1"
  mock_bin="$scenario_dir/bin"
  call_log="$scenario_dir/calls"
  mkdir -p "$mock_bin"
  : >"$call_log"

  local closed="$2" reply="$3"

  cat >"$mock_bin/cuore-hw-laptop-closed" <<SH
#!/bin/bash
exit $closed
SH
  cat >"$mock_bin/cuore-shell" <<SH
#!/bin/bash
echo "cuore-shell \$*" >>"\$CALL_LOG"
[[ $reply == down ]] && exit 1
echo $reply
SH
  for command in cuore-system-wake cuore-hyprland-monitor-clamshell; do
    cat >"$mock_bin/$command" <<SH
#!/bin/bash
echo $command >>"\$CALL_LOG"
SH
  done
  chmod +x "$mock_bin"/*
}

run_lid_open() {
  CALL_LOG="$call_log" PATH="$mock_bin:$PATH" "$lid_open"
  mapfile -t calls <"$call_log"
}

setup_scenario locked 1 ok
run_lid_open
[[ ${calls[*]} == "cuore-shell lock wake" ]] ||
  fail "an open lid on a locked session wakes through the lock service alone" "calls: ${calls[*]}"
pass "an open lid on a locked session wakes through the lock service alone"

setup_scenario unlocked 1 unlocked
run_lid_open
[[ ${calls[*]} == "cuore-shell lock wake cuore-system-wake" ]] ||
  fail "an open lid on an unlocked session wakes the displays itself" "calls: ${calls[*]}"
pass "an open lid on an unlocked session wakes the displays itself"

setup_scenario shell_down 1 down
run_lid_open
[[ ${calls[*]} == "cuore-shell lock wake cuore-system-wake" ]] ||
  fail "an unreachable shell still gets the displays woken" "calls: ${calls[*]}"
pass "an unreachable shell still gets the displays woken"

# Hyprland can replay the switch while the lid is closed, and the lock service
# runs this after any sleep: a closed lid must never light the panel.
setup_scenario closed 0 ok
run_lid_open
[[ ${calls[*]} == "cuore-hyprland-monitor-clamshell" ]] ||
  fail "a closed lid lights nothing and only reconciles displays" "calls: ${calls[*]}"
pass "a closed lid lights nothing and only reconciles displays"

grep -qF 'o.bind("switch:off:Lid Switch", nil, "cuore-system-lid-open", { locked = true })' \
  "$ROOT/default/hypr/bindings/utilities.lua" ||
  fail "opening the lid runs the lid handler"
pass "opening the lid runs the lid handler"

run_node_test <<'JS'
const fs = require('fs')
const qml = fs.readFileSync(path.join(root, 'shell/plugins/lock/Service.qml'), 'utf8')

assert(
  /function wake\(\): string \{\s*if \(!root\.currentlyLocked\(\)\) return "unlocked"\s*root\.runWake\(idleBlankTimer\.resumeMs\)\s*return "ok"/.test(qml),
  'lock wake lights a locked session with the long run-up and says so'
)

const watch = qml.match(/id: sleepWatchTimer[\s\S]*?\n  \}\n/)
assert(watch, 'the lock service watches for a sleep')
assert(/running: root\.lockRequested/.test(watch[0]), 'the sleep watch runs only while locked')
assert(
  /now - lastTickMs > interval \+ sleepThresholdMs/.test(watch[0]),
  'a late tick is what counts as a sleep'
)
assert(
  /if \(slept && root\.lockRequested && !resumeProcess\.running\) resumeProcess\.running = true/.test(watch[0]),
  'a sleep seen while locked runs the resume step'
)
assert(
  /id: resumeProcess\s*command: \["bash", "-c", "cuore-system-lid-open"\]/.test(qml),
  'the resume step is the lid handler, which leaves a closed lid dark'
)

// The idle monitor and the timer read these; without them the run-up is NaN.
assert(/readonly property int idleMs: 5000/.test(qml), 'the blank timer names its short run-up')
assert(/readonly property int resumeMs: 30000/.test(qml), 'and its run-up after a wake')
assert(
  /function armBlankTimer\(delayMs\) \{\s*idleBlankTimer\.interval = delayMs \|\| idleBlankTimer\.idleMs/.test(qml),
  'arming the blank timer without a delay goes back to the short run-up'
)
JS
