vim.pack.add({
  { src = "https://github.com/nvim-lualine/lualine.nvim" },
})

require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
  },

  sections = {
    lualine_a = { "mode" },

    lualine_b = {
      "branch",
      "diff",
      "diagnostics",
    },

    lualine_c = {
      { "filename", path = 1 },
    },

    lualine_x = {
      {
        "lsp_status",
        icon = "",
        symbols = {
          spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
          done = "✓",
          separator = " ",
        },
        show_name = true,
      },
    },

    lualine_y = { "progress" },

    lualine_z = { "location" },
  },
})

-- transparent middle sections; re-applied after lualine rebuilds its highlights on a theme change
local function transparent_sections()
  for _, section in ipairs({ "c", "x" }) do
    for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "inactive" }) do
      vim.api.nvim_set_hl(0, "lualine_" .. section .. "_" .. mode, { bg = "none" })
    end
  end
end

transparent_sections()
vim.api.nvim_create_autocmd("ColorScheme", { callback = transparent_sections })
