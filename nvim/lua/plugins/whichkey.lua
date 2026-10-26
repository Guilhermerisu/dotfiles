vim.pack.add({
  { src = "https://github.com/folke/which-key.nvim" },
})

local wk = require("which-key")

wk.setup({
  preset = "helix",
  delay = 500,
})

wk.add({
  { "<leader>f", group = "find", icon = { icon = "󰍉", color = "azure" } },
  { "<leader>g", desc = "Lazygit", icon = { icon = "", color = "red" } },
  { "<leader>u", desc = "Undotree", icon = { icon = "󰕌", color = "green" } },
  { "<leader>t", group = "toggle", icon = { icon = "", color = "yellow" } },
  { "<leader>x", group = "Problems", icon = { icon = "", color = "orange" } },
})
