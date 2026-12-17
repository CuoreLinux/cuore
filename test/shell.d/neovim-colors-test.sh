#!/bin/bash
# Neovim's colours come from Cuore's own template (D87): for every shipped theme
# without its own neovim.lua, the generated file needs no plugin, names the
# colour scheme "cuore", and paints Neovim with the theme's colours.

source "$(dirname "$0")/base-test.sh"
require_command lua

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

checked=0
for dir in "$ROOT"/themes/*/; do
  name=$(basename "$dir")
  [[ -f $dir/neovim.lua ]] && continue

  home="$TMPDIR/$name"
  next="$home/.local/state/cuore/current/next-theme"
  mkdir -p "$next"
  cp -r "$dir"/. "$next"/
  HOME="$home" CUORE_PATH="$ROOT" PATH="$ROOT/bin:$PATH" "$ROOT/bin/cuore-theme-set-templates" >/dev/null 2>&1 ||
    fail "$name renders its templates"

  colour() { sed -n "s/^$1 = \"\(#[0-9a-fA-F]\{6\}\)\".*/\1/p" "$dir/colors.toml"; }
  result=$(
    lua - "$next/neovim.lua" <<'LUA'
local hl, cmds = {}, {}
vim = {
  o = {}, g = {},
  fn = { exists = function() return 0 end },
  cmd = function(c) cmds[#cmds + 1] = c end,
  api = { nvim_set_hl = function(_, group, spec) hl[group] = spec end },
}
local spec = dofile(arg[1])
assert(#spec == 1 and spec[1][1] == "LazyVim/LazyVim", "only LazyVim's own spec, no plugin to download")
local scheme = spec[1].opts.colorscheme
assert(type(scheme) == "function", "the colour scheme is defined in the file")
scheme()
print(vim.g.colors_name, hl.Normal.bg, hl.Normal.fg, hl.Comment.fg, vim.g.terminal_color_1, vim.o.background)
LUA
  ) || fail "$name's Neovim colours load" "$result"

  read -r scheme bg fg comment term_red background <<<"$result"
  expected_mode=$(sed -n 's/^mode = "\(.*\)"/\1/p' "$dir/colors.toml")
  [[ $scheme == cuore ]] || fail "$name names the colour scheme cuore" "$result"
  [[ $bg == "$(colour background)" && $fg == "$(colour foreground)" ]] || fail "$name paints Neovim's text and background" "$result"
  [[ $comment == "$(colour muted)" ]] || fail "$name colours comments" "$result"
  [[ $term_red == "$(colour red)" ]] || fail "$name sets Neovim's terminal colours" "$result"
  [[ $background == "$expected_mode" ]] || fail "$name tells Neovim it is $expected_mode" "$result"
  checked=$((checked + 1))
done
((checked > 0)) || fail "at least one theme uses Cuore's Neovim colours"
pass "$checked themes colour Neovim from their own palette with no plugin"

hits=$(cd "$ROOT" && grep -rIl 'aether' default bin install config 2>/dev/null || true)
[[ -z $hits ]] || fail "nothing shipped uses aether.nvim" "$hits"
pass "nothing shipped uses aether.nvim"
