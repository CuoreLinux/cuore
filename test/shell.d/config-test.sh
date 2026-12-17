#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

export PATH="$ROOT/bin:$PATH"

require_command jq
require_command lua
require_command python3

jq empty "$ROOT/config/cuore/shell.json"
pass "default shell.json is valid JSON"

jq -e '.version == 1 and (.bar.layout.left | type == "array") and (.bar.layout.center | type == "array") and (.bar.layout.right | type == "array")' "$ROOT/config/cuore/shell.json" >/dev/null
pass "default shell.json has versioned bar layout"

# Pinning the whole row made this fail every time an unrelated widget moved,
# so assert the adjacency the name is about and let the rest of the row change.
jq -e '
  def ids: map(.id // .);
  (.bar.layout.center | ids) as $ids |
  ($ids | index("cuore.weather")) as $weather |
  ($ids | index("cuore.system-update")) as $update |
  $weather != null and $update == $weather + 1
' "$ROOT/config/cuore/shell.json" >/dev/null
pass "default center layout keeps update next to weather"

jq -e '
  (.bar.centerAnchor // "") as $anchor |
  any(.bar.layout.center[]; (.id // .) == $anchor)
' "$ROOT/config/cuore/shell.json" >/dev/null
pass "default center anchor exists in center layout"

jq -e '
  any(.bar.layout.center[]; (.id // .) == "cuore.clock" and (.formatAlt // "") == "d MMMM \u0027W\u0027ww yyyy")
' "$ROOT/config/cuore/shell.json" >/dev/null
pass "default clock date format has no leading zero"

ROOT="$ROOT" python3 <<'PY'
import json
import os
import sys
from pathlib import Path

root = Path(os.environ["ROOT"])
config = json.loads((root / "config/cuore/shell.json").read_text())
manifests = {}
for manifest_path in (root / "shell/plugins").glob("**/*.manifest.json"):
  data = json.loads(manifest_path.read_text())
  manifests[data.get("id", "")] = (manifest_path, data)
for manifest_path in (root / "shell/plugins").glob("**/manifest.json"):
  data = json.loads(manifest_path.read_text())
  manifests[data.get("id", "")] = (manifest_path, data)

entries = []
for section in ("left", "center", "right"):
  entries.extend(config["bar"]["layout"][section])

missing = []
bad = []
for entry in entries:
  widget_id = entry["id"] if isinstance(entry, dict) else str(entry)
  if not widget_id.startswith("cuore."):
    continue

  row = manifests.get(widget_id)
  if row is None:
    missing.append(widget_id)
    continue
  manifest_path, manifest = row

  if "bar-widget" not in manifest.get("kinds", []):
    bad.append(f"{widget_id}: missing bar-widget kind")
  entry_point = manifest.get("entryPoints", {}).get("barWidget")
  if not entry_point:
    bad.append(f"{widget_id}: missing barWidget entry point")
  elif not (manifest_path.parent / entry_point).exists():
    bad.append(f"{widget_id}: missing {entry_point}")

if missing or bad:
  for item in missing:
    print(f"missing manifest for {item}", file=sys.stderr)
  for item in bad:
    print(item, file=sys.stderr)
  sys.exit(1)
PY
pass "default bar widget ids resolve to manifests and entry points"

ROOT="$ROOT" python3 <<'PY'
import os
import sys
from pathlib import Path

root = Path(os.environ["ROOT"])
home = Path.home()
pkgs_candidates = [
  root.parent / "cuore-pkgs/pkgbuilds",
  root.parent / "cuore/cuore-pkgs/pkgbuilds",
  root.parent.parent / "cuore-pkgs/pkgbuilds",
  root.parent / "cuore-pkgs/pkgbuilds",
  root.parent.parent / "cuore-pkgs/pkgbuilds",
  home / "Work/CuoreLinux/cuore-pkgs/pkgbuilds",
]
# Checkouts differ per machine, so allow an explicit pointer at the sibling repo.
# Accepts either the cuore-pkgs checkout or its pkgbuilds/ directory.
override = os.environ.get("CUORE_PKGS_PATH")
if override:
  pkgs_candidates = [Path(override) / "pkgbuilds", Path(override)] + pkgs_candidates
pkgs_root = next((path for path in pkgs_candidates if path.exists()), None)
if pkgs_root is None:
  print("not ok - cuore-pkgs checkout found for PKGBUILD coverage", file=sys.stderr)
  print(
    "looked in:\n  " + "\n  ".join(str(path) for path in pkgs_candidates) +
    "\nset CUORE_PKGS_PATH to the cuore-pkgs checkout",
    file=sys.stderr,
  )
  sys.exit(1)
settings_pkgbuild_path = pkgs_root / "cuore-settings/PKGBUILD"
cuore_pkgbuild_path = pkgs_root / "cuore/PKGBUILD"
if not settings_pkgbuild_path.exists():
  settings_pkgbuild_path = pkgs_root / "cuore-settings-dev/PKGBUILD"
if not cuore_pkgbuild_path.exists():
  cuore_pkgbuild_path = pkgs_root / "cuore-dev/PKGBUILD"
pkgbuild = settings_pkgbuild_path.read_text()
cuore_pkgbuild = cuore_pkgbuild_path.read_text()
errors = []
package_defaults = [
  ("default/uwsm/env.d/10-cuore", "/usr/share/uwsm/env.d/10-cuore", "uwsm/env"),
  ("default/uwsm/default", None, "uwsm/default"),
  ("default/environment.d/10-cuore-fcitx.conf", "/usr/lib/environment.d/10-cuore-fcitx.conf", "environment.d/fcitx.conf"),
  ("default/fontconfig/conf.avail/50-cuore.conf", "/usr/share/fontconfig/conf.avail/50-cuore.conf", "fontconfig/fonts.conf"),
  ("default/xdg-terminal-exec/hyprland-xdg-terminals.list", "/usr/share/xdg-terminal-exec/hyprland-xdg-terminals.list", "xdg-terminals.list"),
  ("default/applications/mimeapps.list", "/usr/share/applications/mimeapps.list", "mimeapps.list"),
  ("etc/fastfetch/config.jsonc", "/etc/fastfetch/config.jsonc", "fastfetch/config.jsonc"),
  ("default/systemd/user/bt-agent.service", "/usr/lib/systemd/user/bt-agent.service", "systemd/user/bt-agent.service"),
  ("default/systemd/user/cuore-sleep-lock.service", "/usr/lib/systemd/user/cuore-sleep-lock.service", "systemd/user/cuore-sleep-lock.service"),
  ("default/systemd/user/cuore-recover-internal-monitor.service", "/usr/lib/systemd/user/cuore-recover-internal-monitor.service", "systemd/user/cuore-recover-internal-monitor.service"),
  ("default/systemd/user/cuore-migrate-notify.service", "/usr/lib/systemd/user/cuore-migrate-notify.service", "systemd/user/cuore-migrate-notify.service"),
  ("default/systemd/user/cuore-tailscale-receive.service", "/usr/lib/systemd/user/cuore-tailscale-receive.service", "systemd/user/cuore-tailscale-receive.service"),
  ("default/systemd/user/cuore-fcitx5.service", "/usr/lib/systemd/user/cuore-fcitx5.service", "systemd/user/cuore-fcitx5.service"),
  ("default/systemd/user/cuore-crash-watch.service", "/usr/lib/systemd/user/cuore-crash-watch.service", "systemd/user/cuore-crash-watch.service"),
  ("default/systemd/zram-generator.conf.d/90-cuore.conf", "/usr/lib/systemd/zram-generator.conf.d/90-cuore.conf", "systemd/zram-generator.conf.d/90-cuore.conf"),
  ("default/systemd/system/plocate-updatedb.service.d/10-cuore.conf", "/usr/lib/systemd/system/plocate-updatedb.service.d/10-cuore.conf", "systemd/system/plocate-updatedb.service.d/10-cuore.conf"),
  ("default/fonts/cuore/cuore.ttf", "/usr/share/fonts/cuore/cuore.ttf", "cuore.ttf"),
  ("default/snapper/root", "/etc/snapper/config-templates/cuore", "snapper/root"),
]

for source, destination, legacy in package_defaults:
  if not (root / source).exists():
    errors.append(f"missing package default source: {source}")
  if (root / "config" / legacy).exists():
    errors.append(f"legacy path still in config/: {legacy}")
  if destination and (source not in pkgbuild or destination not in pkgbuild):
    errors.append(f"PKGBUILD does not explicitly install {source} -> {destination}")

# Existing users have an absolute wants symlink to the old unit path, and the
# migration that repoints it only runs for users who run an update -- the
# opposite of who the notifier is for. Dropping this alias strands them.
notify_alias = 'ln -sfn cuore-migrate-notify.service "$pkgdir/usr/lib/systemd/user/cuore-update-user-notify.service"'
if notify_alias not in pkgbuild:
  errors.append(
    "PKGBUILD does not ship the cuore-update-user-notify.service compatibility "
    "alias, so users who have not run migration 1785095882 lose the login notifier"
  )

alpm_hooks = [
  "00-cuore-update-guard.hook",
  "10-cuore-hyprland-reload-pause.hook",
  "90-cuore-hyprland-reload-resume.hook",
]
for hook in alpm_hooks:
  source = f"default/libalpm/hooks/{hook}"
  destination = f"/usr/share/libalpm/hooks/{hook}"
  if not (root / source).exists():
    errors.append(f"missing package default source: {source}")
  if source not in cuore_pkgbuild or destination not in cuore_pkgbuild:
    errors.append(f"cuore PKGBUILD does not install {source} -> {destination}")

if errors:
  print("\n".join(errors), file=sys.stderr)
  sys.exit(1)
PY
pass "package-owned defaults live outside config"

grep -F 'dofile((os.getenv("CUORE_PATH") or "/usr/share/cuore") .. "/default/hypr/bootstrap.lua")' "$ROOT/config/hypr/hyprland.lua" >/dev/null
grep -F 'require("default.hypr.cuore")' "$ROOT/config/hypr/hyprland.lua" >/dev/null
grep -F 'package.path = home' "$ROOT/default/hypr/bootstrap.lua" >/dev/null
grep -F '/.local/state/?.lua;' "$ROOT/default/hypr/bootstrap.lua" >/dev/null
pass "Hyprland user entrypoint keeps package and state path bootstrap in defaults"

CUORE_PATH="$ROOT" lua <<'LUA'
package.loaded["default.hypr.cuore"] = true
package.loaded["default.hypr.require_optional"] = true
package.loaded["hypr.looknfeel"] = true
package.loaded["cuore.current.theme.hyprland"] = true
package.loaded["unrelated.module"] = true

dofile(os.getenv("CUORE_PATH") .. "/default/hypr/bootstrap.lua")

assert(package.loaded["default.hypr.cuore"] == nil)
assert(package.loaded["default.hypr.require_optional"] == nil)
assert(package.loaded["hypr.looknfeel"] == nil)
assert(package.loaded["cuore.current.theme.hyprland"] == nil)
assert(package.loaded["unrelated.module"] == true)
LUA
pass "Hyprland bootstrap reloads cached Cuore config modules"

TMPDIR=$(mktemp -d)
mkdir -p "$TMPDIR/home/.config/cuore"

ipc_mock_bin="$TMPDIR/ipc-mock"
mkdir -p "$ipc_mock_bin"
cat >"$ipc_mock_bin/cuore-shell" <<'SH'
#!/bin/bash
set -euo pipefail

mkdir -p "$HOME/.local/state/cuore"
printf '%s\n' "$*" >>"$HOME/.local/state/cuore/shell-ipc-calls"
printf 'ok\n'
SH
chmod +x "$ipc_mock_bin/cuore-shell"
export PATH="$ipc_mock_bin:$PATH"

cat >"$TMPDIR/home/.config/cuore/shell.json" <<'JSON'
{
  "version": 1,
  "bar": {
    "layout": {
      "left": [{ "id": "cuore.menu" }, { "id": "cuore.workspaces" }, { "id": "cuore.active-window" }],
      "center": [{ "id": "cuore.clock" }, { "id": "cuore.weather" }, { "id": "cuore.system-update" }, { "id": "cuore.tailscale" }],
      "right": [{ "id": "cuore.tray" }, { "id": "cuore.microphone" }, { "id": "cuore.bluetooth" }]
    }
  },
  "plugins": []
}
JSON

mkdir -p "$TMPDIR/home/.config/cuore/plugins/local.demo-bar"
cat >"$TMPDIR/home/.config/cuore/plugins/local.demo-bar/manifest.json" <<'JSON'
{
  "schemaVersion": 1,
  "id": "local.demo-bar",
  "name": "Demo bar",
  "version": "1.0.0",
  "author": "Test",
  "description": "Replacement bar for config tests",
  "kinds": ["bar"],
  "entryPoints": { "bar": "Bar.qml" }
}
JSON
touch "$TMPDIR/home/.config/cuore/plugins/local.demo-bar/Bar.qml"

if HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar use local.nonexistent-bar 2>/dev/null; then
  fail "bar use accepted an unknown bar option"
fi
pass "bar use rejects an unknown bar option"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar use local.demo-bar
jq -e '.bar.id == "local.demo-bar"' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "shell config selects a bar option"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar reset
jq -e '.bar.id == null' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "shell config resets to built-in bar option"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar move cuore.active-window right
grep -Fqx 'shell moveBarWidget cuore.active-window {"section":"right"}' \
  "$TMPDIR/home/.local/state/cuore/shell-ipc-calls"
pass "bar move accepts a positional target section"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar move cuore.active-window left
grep -Fqx 'shell moveBarWidget cuore.active-window {"section":"left"}' \
  "$TMPDIR/home/.local/state/cuore/shell-ipc-calls"
pass "bar move can restore a widget with positional syntax"

if HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar move cuore.active-window left --section right 2>/dev/null; then
  fail "bar move accepted positional and flagged target sections"
fi
pass "bar move rejects conflicting target section syntax"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar position bottom
jq -e '
  .bar.position == "bottom" and
  .plugins == []
' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "shell config sets bar position"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar transparent true
jq -e '
  .bar.transparent == true and
  .bar.position == "bottom" and
  .plugins == []
' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "shell config sets bar transparency"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar transparent toggle
jq -e '.bar.transparent == false' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "shell config toggles bar transparency"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar set cuore.bluetooth enabled false --json
grep -Fqx 'shell setBarWidget cuore.bluetooth enabled false {}' \
  "$TMPDIR/home/.local/state/cuore/shell-ipc-calls"
pass "bar set accepts false JSON values"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar set cuore.bluetooth optional null --json
grep -Fqx 'shell setBarWidget cuore.bluetooth optional null {}' \
  "$TMPDIR/home/.local/state/cuore/shell-ipc-calls"
pass "bar set accepts null JSON values"

if HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar set cuore.bluetooth broken '{' --json 2>/dev/null; then
  fail "bar set accepted malformed JSON"
fi
pass "bar set rejects malformed JSON"

if HOME="$TMPDIR/home" CUORE_PATH="$ROOT" cuore-bar set cuore.bluetooth broken 'false null' --json 2>/dev/null; then
  fail "bar set accepted multiple JSON values"
fi
pass "bar set rejects multiple JSON values"

mock_bin="$TMPDIR/mock-bin"
mkdir -p "$mock_bin"

cat >"$mock_bin/cuore-refresh-config" <<'SH'
#!/bin/bash
set -euo pipefail

relative_path="${1:-}"
[[ -n $relative_path ]] || exit 1
mkdir -p "$HOME/.config/$(dirname "$relative_path")"
cp "$CUORE_PATH/config/$relative_path" "$HOME/.config/$relative_path"
SH

cat >"$mock_bin/cuore-restart-shell" <<'SH'
#!/bin/bash
set -euo pipefail

mkdir -p "$HOME/.local/state/cuore"
touch "$HOME/.local/state/cuore/restart-shell-called"
SH

cat >"$mock_bin/cuore-shell" <<'SH'
#!/bin/bash
[[ ${CUORE_TEST_SHELL_DOWN:-0} == "1" ]] && exit 1
printf 'ok\n'
SH

cat >"$mock_bin/cuore-installed-service-dropbox" <<'SH'
#!/bin/bash
set -euo pipefail

[[ ${CUORE_TEST_DROPBOX:-0} == "1" ]]
SH

cat >"$mock_bin/cuore-installed-service-tailscale" <<'SH'
#!/bin/bash
set -euo pipefail

[[ ${CUORE_TEST_TAILSCALE:-0} == "1" ]]
SH

chmod +x "$mock_bin"/*
mock_path="$mock_bin:$ROOT/bin:$PATH"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" PATH="$mock_path" CUORE_TEST_DROPBOX=0 CUORE_TEST_TAILSCALE=0 cuore-bar defaults
jq -e --slurpfile defaults "$ROOT/config/cuore/shell.json" '
  .bar == $defaults[0].bar and
  .plugins == []
' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "bar defaults restores the stock bar"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" PATH="$mock_path" CUORE_TEST_DROPBOX=1 CUORE_TEST_TAILSCALE=1 cuore-bar defaults
jq -e '
  def ids: map(.id // .);
  (.bar.layout.right | ids) as $right |
  ($right | index("cuore.tray")) as $tray |
  ($right | index("cuore.tailscale") == $tray + 1) and
  ($right | index("cuore.dropbox") == $tray + 2) and
  (.bar.layout.center | ids | index("cuore.tailscale") == null)
' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "bar defaults places plugins for running optional services"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" PATH="$mock_path" \
  CUORE_TEST_SHELL_DOWN=1 CUORE_TEST_DROPBOX=1 CUORE_TEST_TAILSCALE=1 \
  cuore-bar defaults
jq -e '
  def ids: map(.id // .);
  (.bar.layout.right | ids) as $right |
  ($right | index("cuore.tray")) as $tray |
  ($right | index("cuore.tailscale") == $tray + 1) and
  ($right | index("cuore.dropbox") == $tray + 2) and
  (.bar.layout.center | ids | index("cuore.tailscale") == null)
' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "bar defaults places service widgets without a running shell"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" PATH="$mock_path" CUORE_TEST_DROPBOX=0 CUORE_TEST_TAILSCALE=0 cuore-refresh-shell
jq -e '
  def ids: map(.id // .);
  ([.bar.layout.left, .bar.layout.center, .bar.layout.right] | map(ids) | add) as $all |
  ($all | index("cuore.dropbox") == null) and
  ($all | index("cuore.tailscale") == null)
' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
pass "shell refresh keeps optional service widgets absent when services are unavailable"

HOME="$TMPDIR/home" CUORE_PATH="$ROOT" PATH="$mock_path" CUORE_TEST_DROPBOX=1 CUORE_TEST_TAILSCALE=1 cuore-refresh-shell
jq -e '
  def ids: map(.id // .);
  (.bar.layout.right | ids) as $right |
  ($right | index("cuore.tray")) as $tray |
  ($right | index("cuore.tailscale") == $tray + 1) and
  ($right | index("cuore.dropbox") == $tray + 2) and
  (.bar.layout.center | ids | index("cuore.tailscale") == null)
' "$TMPDIR/home/.config/cuore/shell.json" >/dev/null
[[ -f $TMPDIR/home/.local/state/cuore/restart-shell-called ]] || fail "shell refresh restarts shell"
pass "shell refresh places optional service widgets when services are available"

if grep -RIl 'upgrade-to-quattro\|Cuore 4\.0 is upgraded' "$ROOT/migrations" >/dev/null; then
  fail "4.0 upgrade is not modeled as a migration"
fi
pass "4.0 upgrade is handled outside the migration runner"

