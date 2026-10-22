vim.pack.add({
  { src = "https://github.com/nvim-tree/nvim-web-devicons" },
  { src = "https://github.com/bjarneo/aether.nvim", name = "aether", version = "v3" },
})

-- Omarchy's Ariadne palette (from ~/.local/state/omarchy/current/theme/neovim.lua)
require("aether").setup({
  transparent = true,
  styles = {
    sidebars = "transparent",
    floats = "transparent",
  },
  -- see-through popup menus (completion, :cmdline) with a border instead of a filled box
  on_highlights = function(hl)
    hl.Pmenu = { fg = hl.Pmenu.fg, bg = "NONE" }
    hl.PmenuSbar = { bg = "NONE" }
    hl.BlinkCmpMenu = { link = "Pmenu" }
    hl.BlinkCmpMenuBorder = { link = "FloatBorder" }
    -- which-key: no filled frame, no underlined icons
    hl.WhichKeyBorder = { link = "FloatBorder" }
    hl.WhichKeyIcon = { fg = hl.WhichKey.fg }
    -- comments in the theme's dark_foreground instead of the muted colour, readable over the wallpaper
    hl.Comment = { fg = "#6f8a87", italic = true }
    hl["@comment"] = { link = "Comment" }
    -- explorer: folder icons keep the theme colour (Directory), all names a softer grey
    hl.SnacksPickerFile = { fg = "#9fb2af" }
    hl.SnacksPickerDirectory = { fg = "#9fb2af" }
    -- explorer git status (file name and letter), VS Code-like: modified yellow, new/untracked green,
    -- deleted red, staged teal, conflicts bright red; ignored files stay dim
    hl.SnacksPickerGitStatusModified = { fg = "#f4cd5a" }
    hl.SnacksPickerGitStatusAdded = { fg = "#7bd8a6" }
    hl.SnacksPickerGitStatusUntracked = { fg = "#7bd8a6" }
    hl.SnacksPickerGitStatusDeleted = { fg = "#ff604b" }
    hl.SnacksPickerGitStatusRenamed = { fg = "#61c8d5" }
    hl.SnacksPickerGitStatusStaged = { fg = "#40cfaf" }
    hl.SnacksPickerGitStatusUnmerged = { fg = "#ff8070", bold = true }
    hl.SnacksPickerGitStatusIgnored = { fg = "#3c5654" }
    -- open-file row in the explorer (CursorLine) in the theme's teal selection colour instead of grey
    hl.CursorLine = { bg = "#16302f" }
    -- inlay hints as dim text, no box
    hl.LspInlayHint = { fg = "#3c5654", italic = true }
    -- render-markdown: bold headings, readable quotes, inline code as plain teal text, teal code-block border
    for level = 1, 6 do
      local group = "@markup.heading." .. level .. ".markdown"
      hl[group] = vim.tbl_extend("force", hl[group] or hl["@markup.heading." .. level] or {}, { bold = true })
    end
    hl["@markup.quote"] = { fg = "#d6e6e3" }
    hl["@markup.quote.markdown"] = { fg = "#d6e6e3" }
    hl.RenderMarkdownCodeInline = { fg = "#40cfaf" }
    hl.RenderMarkdownCodeBorder = { bg = "#4ea3ad" }
  end,
  colors = {
    bg = "#040e0e",
    dark_bg = "#030a0a",
    darker_bg = "#020707",
    lighter_bg = "#0d1f1f",

    fg = "#d6e6e3",
    dark_fg = "#6f8a87",
    light_fg = "#bcd0cd",
    bright_fg = "#eef8f6",
    muted = "#3c5654",

    red = "#ff604b",
    yellow = "#f4cd5a",
    orange = "#f59a5b",
    green = "#7bd8a6",
    cyan = "#61c8d5",
    blue = "#61c8d5",
    magenta = "#e69baa",
    brown = "#8a6a5a",

    bright_red = "#ff8070",
    bright_yellow = "#ffdf85",
    bright_green = "#9ce8bf",
    bright_cyan = "#40cfaf",
    bright_blue = "#8adbe5",
    bright_magenta = "#f2b5c1",

    accent = "#40cfaf",
    cursor = "#eef8f6",
    foreground = "#d6e6e3",
    background = "#040e0e",
    selection = "#16302f",
    selection_foreground = "#eef8f6",
    selection_background = "#16302f",
  },
})
-- per-file brand icons (eslint, package.json, tsconfig, vite...) for the explorer, lualine, trouble
require("nvim-web-devicons").setup()
-- devicons only knows next.config.js/.ts; the frontend uses .mjs
require("nvim-web-devicons").set_icon({
  ["next.config.mjs"] = require("nvim-web-devicons").get_icons_by_filename()["next.config.js"],
})

-- snacks asks for icons by full path, but devicons only recognises special files
-- (package.json, tsconfig.json, .gitignore...) by their bare name
local devicons = require("nvim-web-devicons")
local get_icon = devicons.get_icon
devicons.get_icon = function(name, ext, opts)
  return get_icon(name and vim.fs.basename(name), ext, opts)
end

vim.cmd.colorscheme("aether")
-- bright black (ANSI 90) is nearly the background in Ariadne; fastfetch draws its box borders and
-- titles with it, so lift it to the theme's dark_foreground in nvim's terminals
vim.g.terminal_color_8 = "#6f8a87"

vim.api.nvim_set_hl(0, "StatusLine", { bg = "none" })
