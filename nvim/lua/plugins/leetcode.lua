vim.pack.add({
  { src = "https://github.com/kawre/leetcode.nvim" },
  { src = "https://github.com/nvim-lua/plenary.nvim" },
  { src = "https://github.com/MunifTanjim/nui.nvim" },
})

-- LeetCode configuration
require("leetcode").setup({
  lang = "typescript",
})
