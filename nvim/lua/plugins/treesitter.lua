vim.pack.add({
  { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
})

-- main branch: parsers are installed explicitly (async, no-op when already installed)
require("nvim-treesitter").install({
  "lua",
  "typescript",
  "tsx",
  "javascript",
  "c_sharp",
  "python",
  "sql",
  "json",
  "html",
  "css",
  "bash",
  "markdown",
})

-- main branch: highlighting and indent are enabled per buffer
vim.api.nvim_create_autocmd("FileType", {
  callback = function(event)
    if not pcall(vim.treesitter.start, event.buf) then
      return
    end
    vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

-- update parsers when nvim-treesitter itself is updated
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(event)
    if event.data.spec.name == "nvim-treesitter" and event.data.kind == "update" then
      vim.cmd("TSUpdate")
    end
  end,
})
