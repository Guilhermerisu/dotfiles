vim.pack.add({
  { src = "https://github.com/echasnovski/mini.pairs" },
  { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
})

-- auto-close brackets and quotes
require("mini.pairs").setup()

-- render headings, lists, code blocks and tables inside markdown buffers
require("render-markdown").setup({
  completions = { blink = { enabled = true } },
})
