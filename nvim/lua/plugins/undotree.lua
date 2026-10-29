-- built into Neovim 0.12 as an optional package; :Undotree toggles it
vim.cmd.packadd("nvim.undotree")

vim.keymap.set("n", "<leader>u", vim.cmd.Undotree, { desc = "Toggle Undotree" })
