vim.pack.add({
  { src = "https://github.com/mason-org/mason.nvim" },
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/seblyng/roslyn.nvim" },
})

--------------------------------------------------
-- Mason
--------------------------------------------------

require("mason").setup({
  registries = {
    "github:mason-org/mason-registry",
    "github:Crashdummyy/mason-registry",
  },
})

--------------------------------------------------
-- blink completion capabilities
--------------------------------------------------

local capabilities = require("blink.cmp").get_lsp_capabilities()

--------------------------------------------------
-- Lua
--------------------------------------------------

vim.lsp.config("lua_ls", {
  capabilities = capabilities,
  -- inside this config, load the nvim runtime and plugins so globals like Snacks/MiniIcons resolve
  on_init = function(client)
    local root = client.workspace_folders and client.workspace_folders[1].name
    if not root or vim.fn.resolve(root) ~= vim.fn.resolve(vim.fn.stdpath("config")) then
      return
    end
    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
      runtime = { version = "LuaJIT" },
      workspace = {
        checkThirdParty = false,
        library = vim.api.nvim_get_runtime_file("lua", true),
      },
    })
  end,
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
    },
  },
})

--------------------------------------------------
-- Typescript / Javascript
--------------------------------------------------

vim.lsp.config("vtsls", {
  capabilities = capabilities,
})

vim.lsp.config("eslint", {
  capabilities = capabilities,
})

vim.lsp.config("tailwindcss", {
  capabilities = capabilities,
})

--------------------------------------------------
-- Python
--------------------------------------------------

vim.lsp.config("pyright", {
  capabilities = capabilities,
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "basic",
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "openFilesOnly",
      },
    },
  },
})

--------------------------------------------------
-- C#
--------------------------------------------------

require("roslyn").setup({})

--------------------------------------------------
-- enable servers
--------------------------------------------------

vim.lsp.enable({
  "lua_ls",
  "vtsls",
  "eslint",
  "tailwindcss",
  "pyright",
})

--------------------------------------------------
-- keymaps
--------------------------------------------------

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    vim.keymap.set("n", "<leader>xd", vim.lsp.buf.definition, { buffer = event.buf, desc = "LSP Definition" })
    vim.keymap.set("n", "<leader>xr", vim.lsp.buf.references, { buffer = event.buf, desc = "LSP References" })
    vim.keymap.set("n", "<leader>xk", vim.lsp.buf.hover, { buffer = event.buf, desc = "LSP Hover Docs" })
    vim.keymap.set("n", "<leader>xn", vim.lsp.buf.rename, { buffer = event.buf, desc = "LSP Rename Symbol" })
    vim.keymap.set("n", "<leader>xa", vim.lsp.buf.code_action, { buffer = event.buf, desc = "LSP Code Action" })
  end,
})
