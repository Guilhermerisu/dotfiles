vim.pack.add({
  { src = "https://github.com/echasnovski/mini.icons" },
  { src = "https://github.com/folke/tokyonight.nvim" },
})

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- Follow the active Omarchy theme: Omarchy writes a LazyVim-style spec for it
-- (plugin + opts + colorscheme name) to this file on every `omarchy theme set`.
local omarchy_dir = vim.fn.expand("~/.local/state/omarchy/current")
local omarchy_spec = omarchy_dir .. "/theme/neovim.lua"

local transparent = {
  transparent = true,
  styles = { sidebars = "transparent", floats = "transparent" },
}

local function apply_omarchy_theme()
  local ok, spec = pcall(dofile, omarchy_spec)
  if not ok or type(spec) ~= "table" then
    return false
  end

  local colorscheme
  for _, entry in ipairs(spec) do
    local repo = entry[1]
    if repo == "LazyVim/LazyVim" then
      colorscheme = entry.opts and entry.opts.colorscheme
    elseif type(repo) == "string" and repo:find("/") then
      local name = entry.name or repo:match("[^/]+$")
      vim.pack.add({ { src = "https://github.com/" .. repo, name = name, version = entry.branch } })
      if entry.opts then
        local module = name:gsub("%.nvim$", "")
        local has_mod, mod = pcall(require, module)
        if has_mod and mod.setup then
          mod.setup(vim.tbl_deep_extend("force", entry.opts, transparent))
        end
      end
    end
  end

  return colorscheme ~= nil and pcall(vim.cmd.colorscheme, colorscheme)
end

local function apply_theme()
  if not apply_omarchy_theme() then
    require("tokyonight").setup(vim.tbl_extend("force", { style = "night", terminal_colors = true }, transparent))
    vim.cmd.colorscheme("tokyonight-night")
  end
  vim.api.nvim_set_hl(0, "StatusLine", { bg = "none" })
end

apply_theme()

-- re-apply when the Omarchy theme changes while nvim is open
local watcher = vim.uv.new_fs_event()
if watcher then
  watcher:start(omarchy_dir, {}, function(_, filename)
    if filename == "theme.name" then
      vim.schedule(apply_theme)
    end
  end)
end
