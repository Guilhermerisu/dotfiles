vim.pack.add({
  { src = "https://github.com/echasnovski/mini.pairs" },
  { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
})

-- auto-close brackets and quotes
require("mini.pairs").setup()

-- render headings, lists, code blocks and tables inside markdown buffers
-- transparent: headings are coloured, underlined text instead of filled bars, and code blocks
-- get a thin line above and below instead of a filled box
require("render-markdown").setup({
  completions = { blink = { enabled = true } },
  heading = { backgrounds = {} },
  code = {
    disable_background = true,
    border = "thin",
    above = "─",
    below = "─",
    language_border = "─",
  },
})

-- wrap long markdown lines between words, keeping list indentation
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
  end,
})
