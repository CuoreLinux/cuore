#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

mock_bin="$test_tmp/bin"
mkdir -p "$mock_bin" "$test_tmp/home" "$test_tmp/home/.hermes/profiles/james"

for command in xdg-user-dirs-update xdg-settings xdg-mime; do
  printf '#!/bin/bash\nexit 0\n' >"$mock_bin/$command"
done
chmod +x "$mock_bin"/*

# Isolate both setup leaves and application refresh. Refresh also invokes the
# mise leaf through CUORE_PATH, independently of CUORE_INSTALL.
fixture="$test_tmp/cuore"
mkdir -p "$fixture/bin" "$test_tmp/install/user"
cp "$ROOT/bin/cuore-provision-user" "$ROOT/bin/cuore-done" "$fixture/bin/"
ln -s "$ROOT/default" "$fixture/default"
printf '#!/bin/bash\nexit 0\n' >"$fixture/bin/cuore-refresh-applications"
chmod +x "$fixture/bin/cuore-refresh-applications"
: >"$test_tmp/install/user/all.sh"

provision() {
  HOME="$test_tmp/home" PATH="$mock_bin:$fixture/bin:$PATH" CUORE_PATH="$fixture" \
    CUORE_INSTALL="$test_tmp/install" bash "$fixture/bin/cuore-provision-user" "$@" >/dev/null ||
    fail "cuore-provision-user finishes"
}
provision

# AI tools are choices (D78): provisioning links no agent skills and makes no
# folders for AI tools; an existing tool's folder is left as it was.
[[ ! -e $test_tmp/home/.hermes/skills ]] || fail "provisioning links no skills into an existing Hermes folder"
pass "provisioning leaves an existing AI tool folder alone"

rm -rf "${test_tmp:?}/home"
mkdir -p "$test_tmp/home"
provision --force
for directory in .agents .claude .codex .pi .hermes .gemini; do
  [[ ! -e $test_tmp/home/$directory ]] || fail "provisioning makes no AI tool folders" "$directory"
done
pass "provisioning makes no AI tool folders"
