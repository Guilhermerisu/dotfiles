vim.pack.add({
  { src = "https://github.com/folke/snacks.nvim" },
})

require("snacks").setup({
  picker = {
    enabled = true,
    -- no tree lines, just indentation
    icons = { tree = { vertical = "  ", middle = "  ", last = "  " } },
    sources = {
      -- no search box in the explorer; `/` still opens it when needed
      explorer = {
        layout = {
          preset = "sidebar",
          hidden = { "input" },
          layout = { width = 50, position = "right" },
        },
        -- no separator line between the explorer (on the right) and the code: a vertical separator
        -- belongs to the window on its left, so hide it on the code window next to the explorer
        on_show = function(picker)
          local root = picker.layout.root.win
          local left = vim.api.nvim_win_call(root, function()
            return vim.fn.win_getid(vim.fn.winnr("h"))
          end)
          if left ~= 0 and left ~= root then
            local fillchars = vim.wo[left].fillchars ~= "" and vim.wo[left].fillchars or vim.o.fillchars
            vim.wo[left].fillchars = (fillchars == "" and "" or fillchars .. ",") .. "vert: "
          end
        end,
      },
    },
  },
  bigfile = { enabled = true },
  explorer = { enabled = true },
  quickfile = { enabled = true },
  animate = { enabled = true },
  input = { enabled = true },
  notifier = { enabled = true },
  scroll = { enabled = true },
  statuscolumn = { enabled = true },
  words = { enabled = false },
  indent = { enabled = true },
  lazygit = { enabled = true, win = { width = 0, height = 0, border = "none" } },
  dashboard = {
    enabled = true,
    -- fastfetch with my own logo (fastfetch-logo.txt, dashboard only) in the theme teal; its output is 155 columns
    -- by 50 lines; ttl = 0 runs it fresh each time
    width = 155,
    sections = {
      {
        section = "terminal",
        cmd = "fastfetch --logo " .. vim.fn.stdpath("config") .. "/fastfetch-logo.txt --logo-color-1 '#40cfaf'",
        height = 50,
        ttl = 0,
        padding = 1,
      },
    },
    preset = {
      header = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝
      ]],
      keys = {
        {
          icon = " ",
          key = "f",
          desc = "Find File",
          action = function()
            Snacks.dashboard.pick("files")
          end,
        },

        {
          icon = " ",
          key = "p",
          desc = "Projects",
          action = function()
            Snacks.picker.projects()
          end,
        },

        { icon = " ", key = "s", desc = "Restore Session", section = "session" },

        { icon = "󰒲 ", key = "l", desc = "Leetcode", action = ":Leet" },

        {
          icon = " ",
          key = "c",
          desc = "Config",
          action = function()
            Snacks.dashboard.pick("files", { cwd = vim.fn.stdpath("config") })
          end,
        },

        { icon = " ", key = "q", desc = "Quit", action = ":qa" },

        { section = "recent_files", gap = 2 },
      },
    },
  },
})

local function project_root()
  return vim.fs.root(0, ".git") or vim.fn.expand("%:p:h")
end

vim.keymap.set("n", "<leader>fe", function()
  Snacks.explorer({ cwd = project_root() })
end, { desc = "File Explorer" })

vim.keymap.set("n", "<leader>ff", function()
  Snacks.picker.smart({ cwd = project_root() })
end, { desc = "Find Files" })

vim.keymap.set("n", "<leader>fg", function()
  Snacks.picker.grep({ cwd = project_root() })
end, { desc = "Grep" })

vim.keymap.set("n", "<leader>fr", function()
  Snacks.picker.recent()
end, { desc = "Recent Files" })

vim.keymap.set("n", "<leader>fc", function()
  Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
end, { desc = "Find Config File" })

vim.keymap.set({ "n", "x" }, "<leader>fw", function()
  Snacks.picker.grep_word()
end, { desc = "Grep Word / Selection" })

-- :q on the last file window quits nvim, instead of leaving the explorer (and other
-- helper windows like help, quickfix, undotree or Trouble) behind
vim.api.nvim_create_autocmd("QuitPre", {
  callback = function()
    local current = vim.api.nvim_get_current_win()
    local helpers = {}
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      local buftype = vim.bo[vim.api.nvim_win_get_buf(win)].buftype
      local float = vim.api.nvim_win_get_config(win).relative ~= ""
      if win ~= current and not float and (buftype == "" or buftype == "terminal") then
        return
      end
      if win ~= current and buftype ~= "terminal" then
        helpers[#helpers + 1] = win
      end
    end
    for _, picker in ipairs(Snacks.picker.get()) do
      picker:close()
    end
    for _, win in ipairs(helpers) do
      pcall(vim.api.nvim_win_close, win, true)
    end
  end,
})
