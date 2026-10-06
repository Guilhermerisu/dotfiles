vim.pack.add({
  { src = "https://github.com/nvim-lualine/lualine.nvim" },
})

-- the colorscheme's lualine colours with every background removed; the mode/location
-- blocks keep their per-mode colour as text colour instead
local function transparent_theme()
  package.loaded["lualine.themes.auto"] = nil
  local theme = vim.deepcopy(require("lualine.themes.auto"))
  for _, mode in pairs(theme) do
    for section, color in pairs(mode) do
      mode[section] = {
        fg = section == "a" and color.bg or color.fg,
        bg = "none",
        gui = section == "a" and "bold" or nil,
      }
    end
  end
  return theme
end

local opts = {
  options = {
    theme = transparent_theme(),
    globalstatus = true,
    section_separators = "",
    component_separators = "",
  },

  sections = {
    lualine_a = { "mode" },

    lualine_b = {
      "branch",
      "diff",
      {
        "diagnostics",
        symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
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
}

require("lualine").setup(opts)

-- rebuild the theme when the colorscheme changes
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    opts.options.theme = transparent_theme()
    require("lualine").setup(opts)
  end,
})

-- the statusline only redraws on its own timer; show/hide the recording indicator right away
vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
  callback = function()
    vim.schedule(function()
      require("lualine").refresh()
    end)
  end,
})
