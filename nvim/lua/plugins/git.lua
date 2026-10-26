vim.pack.add({
  { src = "https://github.com/lewis6991/gitsigns.nvim" },
})

-- change markers in the gutter and inline blame only; git commands go through lazygit
require("gitsigns").setup({
  current_line_blame = true,

  current_line_blame_opts = {
    delay = 1000,
    virt_text_pos = "eol",
  },
})

vim.keymap.set("n", "<leader>gg", function()
  Snacks.lazygit()
end, { desc = "Lazygit" })
