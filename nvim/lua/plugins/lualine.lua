vim.pack.add({
  { src = "https://github.com/nvim-lualine/lualine.nvim" },
})

require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
    section_separators = { left = "", right = "" },
    component_separators = "",
  },

  sections = {
    lualine_a = { "mode" },

    lualine_b = {
      "branch",
      "diff",
      {
        "diagnostics",
        symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
      },
    },

    lualine_c = {
      { "filename", path = 1 },
    },

    lualine_x = {
      {
        function()
          return "󰑋 @" .. vim.fn.reg_recording()
        end,
        cond = function()
          return vim.fn.reg_recording() ~= ""
        end,
      },
      {
        "lsp_status",
        icon = "",
        symbols = {
          spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
          done = "✓",
          separator = " ",
        },
        show_name = true,
        ignore_lsp = { "copilot" },
      },
      "filetype",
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

-- the statusline only redraws on its own timer; show/hide the recording indicator right away
vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
  callback = function()
    vim.schedule(function()
      require("lualine").refresh()
    end)
  end,
})
