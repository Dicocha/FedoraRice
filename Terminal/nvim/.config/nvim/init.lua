-- Neovim mínimo con la paleta Gruvbox que ya usas en la terminal.
-- Objetivo: comodo de leer, no configuracion minima.

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.laststatus = 3
vim.opt.splitkeep = "screen"
vim.opt.confirm = true

-- Paleta Gruvbox Dark (60-30-10), los mismos hex de themes/gruvbox_dark.toml
local gruvbox = {
  bg0      = "#282828",
  bg1      = "#3c3836",
  bg2      = "#504945",
  fg1      = "#ebdbb2",
  fg0      = "#fbf1c7",
  red      = "#fb4934",
  green    = "#b8bb26",
  yellow   = "#fabd2f",
  blue     = "#83a598",
  magenta  = "#fe8019",
  cyan     = "#8ec07c",
  neutral  = "#a89984",
}

vim.api.nvim_set_hl(0, "Normal",      { fg = gruvbox.fg1,    bg = gruvbox.bg0 })
vim.api.nvim_set_hl(0, "NormalNC",   { fg = gruvbox.fg1,    bg = gruvbox.bg1 })
vim.api.nvim_set_hl(0, "NormalFloat",{ fg = gruvbox.fg0,    bg = gruvbox.bg1 })
vim.api.nvim_set_hl(0, "FloatBorder",{ fg = gruvbox.bg2 })
vim.api.nvim_set_hl(0, "CursorLine", { bg = gruvbox.bg1 })
vim.api.nvim_set_hl(0, "CursorColumn", { bg = gruvbox.bg1 })
vim.api.nvim_set_hl(0, "LineNr",     { fg = gruvbox.bg2 })
vim.api.nvim_set_hl(0, "CursorLineNr",{ fg = gruvbox.yellow, bg = gruvbox.bg1 })

vim.api.nvim_set_hl(0, "Comment",    { fg = gruvbox.neutral, italic = true })
vim.api.nvim_set_hl(0, "String",     { fg = gruvbox.green })
vim.api.nvim_set_hl(0, "Number",     { fg = gruvbox.magenta })
vim.api.nvim_set_hl(0, "Boolean",    { fg = gruvbox.magenta })
vim.api.nvim_set_hl(0, "Function",   { fg = gruvbox.blue })
vim.api.nvim_set_hl(0, "Identifier", { fg = gruvbox.cyan })
vim.api.nvim_set_hl(0, "Keyword",    { fg = gruvbox.red })
vim.api.nvim_set_hl(0, "Operator",   { fg = gruvbox.neutral })
vim.api.nvim_set_hl(0, "Type",       { fg = gruvbox.yellow })
vim.api.nvim_set_hl(0, "PreProc",    { fg = gruvbox.yellow })

vim.api.nvim_set_hl(0, "Visual",     { bg = gruvbox.bg2 })
vim.api.nvim_set_hl(0, "Search",     { fg = gruvbox.yellow, bg = gruvbox.bg2, bold = true })
vim.api.nvim_set_hl(0, "IncSearch",  { fg = gruvbox.bg0,    bg = gruvbox.yellow, bold = true })
vim.api.nvim_set_hl(0, "StatusLine", { fg = gruvbox.bg1,    bg = gruvbox.bg0, reverse = true })
vim.api.nvim_set_hl(0, "StatusLineNC", { fg = gruvbox.bg1, bg = gruvbox.bg1 })
vim.api.nvim_set_hl(0, "VertSplit",  { fg = gruvbox.bg2 })
vim.api.nvim_set_hl(0, "WarningMsg", { fg = gruvbox.yellow })
vim.api.nvim_set_hl(0, "ErrorMsg",   { fg = gruvbox.red })
vim.api.nvim_set_hl(0, "DiagnosticError", { fg = gruvbox.red })
vim.api.nvim_set_hl(0, "DiagnosticWarn",  { fg = gruvbox.yellow })