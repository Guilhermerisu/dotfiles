require("config.remote_clipboard").setup()
local opt = vim.opt

vim.g.mapleader = " "
vim.g.maplocalleader = " "

opt.number = true
opt.relativenumber = true
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2

opt.termguicolors = true
opt.signcolumn = "yes"

opt.clipboard = "unnamedplus"

opt.undofile = true

opt.updatetime = 250 -- faster CursorHold (gitsigns, LSP highlights)
opt.confirm = true -- ask instead of failing on :q with unsaved changes

-- rounded border on every float that doesn't set its own (LSP hover, signature help, completion)
opt.winborder = "rounded"

opt.showmode = false
opt.cmdheight = 0
opt.showtabline = 0 -- no tab bar (leetcode.nvim opens each problem in a new tab)

local icons = {
  [vim.diagnostic.severity.ERROR] = " ",
  [vim.diagnostic.severity.WARN] = " ",
  [vim.diagnostic.severity.INFO] = " ",
  [vim.diagnostic.severity.HINT] = "󰌵 ",
}

vim.diagnostic.config({
  signs = {
    text = icons,
    numhl = {
      [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
      [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
      [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
      [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
    },
  },

  virtual_text = {
    spacing = 2,
    source = "if_many",
    prefix = function(diagnostic)
      return icons[diagnostic.severity]
    end,
  },

  underline = true,
  severity_sort = true,
  update_in_insert = false,
})
