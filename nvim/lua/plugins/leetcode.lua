local specs = {
  { src = "https://github.com/kawre/leetcode.nvim" },
  { src = "https://github.com/nvim-lua/plenary.nvim" },
  { src = "https://github.com/MunifTanjim/nui.nvim" },
}

local function setup()
  require("leetcode").setup({
    lang = "typescript",
  })
end

-- `nvim leetcode.nvim` still opens it at startup
if vim.fn.argv(0) == "leetcode.nvim" then
  vim.pack.add(specs)
  setup()
  return
end

-- otherwise load on the first :Leet
vim.pack.add(specs, { load = false })

vim.api.nvim_create_user_command("Leet", function(cmd)
  vim.api.nvim_del_user_command("Leet")
  for _, name in ipairs({ "plenary.nvim", "nui.nvim", "leetcode.nvim" }) do
    vim.cmd.packadd(name)
  end
  setup()
  vim.cmd("Leet " .. cmd.args)
end, { nargs = "*", desc = "Open leetcode.nvim" })
