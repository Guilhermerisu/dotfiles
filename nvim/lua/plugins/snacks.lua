vim.pack.add({
  { src = "https://github.com/folke/snacks.nvim" },
})

local DASHBOARD_IMAGE = vim.fn.expand("~/.local/share/nvim/dashboard.webp")
local DASHBOARD_IMAGE_ROWS = 34
local DASHBOARD_IMAGE_MARK = "\226\160\128" -- U+2800 braille blank (LuaJIT has no \u escapes)

-- inside tmux, snacks.image only learns the outer terminal from a version query that doesn't
-- reliably come back, and then falls back to drawing images at the window's corner; tell it
-- we're in Ghostty so it uses unicode placeholders (placed exactly, and they survive redraws)
if vim.env.TMUX and vim.env.GHOSTTY_RESOURCES_DIR then
  vim.env.SNACKS_GHOSTTY = "1"
end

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
    -- a real image (kitty graphics, drawn by Snacks.image below) on the left, fastfetch's info
    -- boxes (no logo) on the right; the image lives outside the repo
    width = 72,
    pane_gap = 4,
    sections = {
      {
        pane = 1,
        -- blank block the image is placed over; the braille blank marks its top-left corner
        text = { { DASHBOARD_IMAGE_MARK } },
        padding = DASHBOARD_IMAGE_ROWS - 1,
        enabled = function()
          return vim.uv.fs_stat(DASHBOARD_IMAGE) ~= nil
        end,
      },
      -- 28 lines next to the 33-row image: a 2-line spacer centres it vertically
      -- (terminal sections ignore top padding)
      { pane = 2, text = " ", padding = 1 },
      { pane = 2, section = "terminal", cmd = "fastfetch --logo none", height = 28, ttl = 0, padding = 1 },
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

vim.keymap.set("n", "<leader>fk", function()
  Snacks.picker.keymaps()
end, { desc = "Keymaps" })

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

local function place_dashboard_image(buf)
  Snacks.image.placement.clean(buf)
  for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    local col = line:find(DASHBOARD_IMAGE_MARK, 1, true)
    if col then
      -- overlay mode (as for images in markdown): drawn row by row over the blank block's lines,
      -- at the marker's column, instead of as virtual lines pushed below it
      Snacks.image.placement.new(buf, DASHBOARD_IMAGE, {
        inline = true,
        conceal = true,
        pos = { row, col - 1 },
        range = { row, col - 1, row + DASHBOARD_IMAGE_ROWS - 1, col - 1 + 72 },
        width = 72,
        height = DASHBOARD_IMAGE_ROWS,
      })
      return
    end
  end
end

-- put the real dashboard image over its blank block after every (re)draw of the dashboard. A redraw
-- rewrites the buffer and pushes the old image to its end, and it also happens on resize (opening the
-- explorer) while another window is focused, so find the dashboard's buffer instead of using the current one
vim.api.nvim_create_autocmd("User", {
  pattern = "SnacksDashboardUpdatePost",
  callback = function()
    if not vim.uv.fs_stat(DASHBOARD_IMAGE) then
      return
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "snacks_dashboard" then
        place_dashboard_image(buf)
      end
    end
  end,
})
