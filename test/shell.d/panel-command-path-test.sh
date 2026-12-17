#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

if matches=$(rg -n 'root\.bar\.cuorePath|/bin/cuore-' "$ROOT/shell/plugins/panels" -g '*.qml'); then
  fail "panels do not resolve cuore helpers through bar paths" "$matches"
fi

pass "panels avoid bar path resolution for cuore helpers"
