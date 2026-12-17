-- Cuore's own Neovim colours, generated from the current theme (D87). Themes
-- that ship their own neovim.lua (a published colour scheme) replace this file.
local c = {
  bg = "{{ background }}",
  dark_bg = "{{ dark_background }}",
  darker_bg = "{{ darker_background }}",
  lighter_bg = "{{ lighter_background }}",

  fg = "{{ foreground }}",
  dark_fg = "{{ dark_foreground }}",
  light_fg = "{{ light_foreground }}",
  bright_fg = "{{ bright_foreground }}",
  muted = "{{ muted }}",

  red = "{{ red }}",
  yellow = "{{ yellow }}",
  orange = "{{ orange }}",
  green = "{{ green }}",
  cyan = "{{ cyan }}",
  blue = "{{ blue }}",
  magenta = "{{ magenta }}",
  brown = "{{ brown }}",

  bright_red = "{{ bright_red }}",
  bright_yellow = "{{ bright_yellow }}",
  bright_green = "{{ bright_green }}",
  bright_cyan = "{{ bright_cyan }}",
  bright_blue = "{{ bright_blue }}",
  bright_magenta = "{{ bright_magenta }}",

  accent = "{{ accent }}",
  selection = "{{ selection }}",
  selection_fg = "{{ selection_foreground }}",
  selection_bg = "{{ selection_background }}",
}

local function cuore_colors()
  vim.cmd("highlight clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end
  vim.o.termguicolors = true
  vim.o.background = "{{ mode }}" == "light" and "light" or "dark"
  vim.g.colors_name = "cuore"

  local groups = {
    -- Editor
    Normal = { fg = c.fg, bg = c.bg },
    NormalFloat = { fg = c.fg, bg = c.dark_bg },
    FloatBorder = { fg = c.muted, bg = c.dark_bg },
    FloatTitle = { fg = c.accent, bg = c.dark_bg, bold = true },
    Cursor = { fg = c.bg, bg = c.bright_fg },
    CursorLine = { bg = c.lighter_bg },
    CursorColumn = { bg = c.lighter_bg },
    ColorColumn = { bg = c.lighter_bg },
    LineNr = { fg = c.muted },
    CursorLineNr = { fg = c.accent, bold = true },
    SignColumn = { bg = c.bg },
    FoldColumn = { fg = c.muted, bg = c.bg },
    Folded = { fg = c.dark_fg, bg = c.lighter_bg },
    VertSplit = { fg = c.darker_bg },
    WinSeparator = { fg = c.darker_bg },
    Visual = { fg = c.selection_fg, bg = c.selection_bg },
    Search = { fg = c.bg, bg = c.yellow },
    IncSearch = { fg = c.bg, bg = c.orange },
    CurSearch = { fg = c.bg, bg = c.orange },
    MatchParen = { fg = c.accent, bold = true, underline = true },
    NonText = { fg = c.muted },
    Whitespace = { fg = c.lighter_bg },
    EndOfBuffer = { fg = c.bg },
    StatusLine = { fg = c.fg, bg = c.dark_bg },
    StatusLineNC = { fg = c.muted, bg = c.darker_bg },
    TabLine = { fg = c.dark_fg, bg = c.dark_bg },
    TabLineSel = { fg = c.bright_fg, bg = c.lighter_bg, bold = true },
    TabLineFill = { bg = c.darker_bg },
    WinBar = { fg = c.dark_fg },
    Pmenu = { fg = c.fg, bg = c.dark_bg },
    PmenuSel = { fg = c.selection_fg, bg = c.selection_bg },
    PmenuSbar = { bg = c.lighter_bg },
    PmenuThumb = { bg = c.muted },
    Title = { fg = c.accent, bold = true },
    Directory = { fg = c.blue },
    Question = { fg = c.green },
    MoreMsg = { fg = c.green },
    ModeMsg = { fg = c.fg, bold = true },
    WarningMsg = { fg = c.yellow },
    ErrorMsg = { fg = c.red, bold = true },
    SpellBad = { sp = c.red, undercurl = true },
    SpellCap = { sp = c.yellow, undercurl = true },

    -- Syntax; tree-sitter and LSP groups link to these by default.
    Comment = { fg = c.muted, italic = true },
    Constant = { fg = c.orange },
    String = { fg = c.green },
    Character = { fg = c.green },
    Number = { fg = c.orange },
    Boolean = { fg = c.orange },
    Identifier = { fg = c.fg },
    Function = { fg = c.blue },
    Statement = { fg = c.magenta },
    Keyword = { fg = c.magenta },
    Operator = { fg = c.cyan },
    PreProc = { fg = c.yellow },
    Type = { fg = c.yellow },
    Special = { fg = c.cyan },
    Delimiter = { fg = c.dark_fg },
    Underlined = { underline = true },
    Todo = { fg = c.bg, bg = c.accent, bold = true },
    Error = { fg = c.red },

    -- Diagnostics and changes
    DiagnosticError = { fg = c.red },
    DiagnosticWarn = { fg = c.yellow },
    DiagnosticInfo = { fg = c.blue },
    DiagnosticHint = { fg = c.cyan },
    DiagnosticOk = { fg = c.green },
    DiagnosticUnderlineError = { sp = c.red, undercurl = true },
    DiagnosticUnderlineWarn = { sp = c.yellow, undercurl = true },
    DiagnosticUnderlineInfo = { sp = c.blue, undercurl = true },
    DiagnosticUnderlineHint = { sp = c.cyan, undercurl = true },
    DiffAdd = { fg = c.green, bg = c.lighter_bg },
    DiffChange = { fg = c.yellow, bg = c.lighter_bg },
    DiffDelete = { fg = c.red, bg = c.lighter_bg },
    DiffText = { fg = c.bg, bg = c.yellow },
    Added = { fg = c.green },
    Changed = { fg = c.yellow },
    Removed = { fg = c.red },
  }
  for group, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, group, spec)
  end

  local terminal = {
    c.darker_bg, c.red, c.green, c.yellow, c.blue, c.magenta, c.cyan, c.fg,
    c.muted, c.bright_red, c.bright_green, c.bright_yellow, c.bright_blue, c.bright_magenta, c.bright_cyan, c.bright_fg,
  }
  for index, colour in ipairs(terminal) do
    vim.g["terminal_color_" .. (index - 1)] = colour
  end
end

return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = cuore_colors,
    },
  },
}
