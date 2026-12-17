#!/bin/bash
# Cuore installs for the person at the keyboard: there is no "prepare for
# another owner" install and no factory reset that hands over to a first-boot
# owner setup (D112).

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

for file in bin/cuore-provision-owner bin/cuore-system-factory-reset bin/cuore-system-factory-reset-finish \
  install/provisioning/cuore-provision-owner.service install/provisioning/cuore-system-factory-reset-finish.service; do
  [[ ! -e $ROOT/$file ]] || fail "$file is gone"
done
pass "the first-boot owner setup and the factory reset are gone"

leftovers=$(cd "$ROOT" && grep -rnE 'defer[-_]provisioning|cuore-provision-owner|cuore-system-factory-reset|provisioning/pending' \
  bin install default config migrations manual 2>/dev/null || true)
[[ -z $leftovers ]] || fail "nothing refers to the owner handover" "$leftovers"
pass "nothing refers to the owner handover"

! grep -q '"setup.reset"' "$ROOT/default/cuore/cuore-menu.jsonc" || fail "the menu offers no Reset Computer"
pass "the menu offers no Reset Computer"

# The option is refused while the arguments are read, before anything runs.
for command in cuore-apply-system cuore-apply-hardware; do
  out=$("$ROOT/bin/$command" --defer-provisioning 2>&1 || true)
  [[ $out == *"Unknown option: --defer-provisioning"* ]] || fail "$command no longer accepts --defer-provisioning" "$out"
done
pass "system setup always needs the installed user"
