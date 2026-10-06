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
  settings = {
    typescript = {
      inlayHints = {
        parameterNames = { enabled = "literals" },
        variableTypes = { enabled = false },
        functionLikeReturnTypes = { enabled = true },
        enumMemberValues = { enabled = true },
      },
    },
  },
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

vim.lsp.config("roslyn", {
  settings = {
    ["csharp|inlay_hints"] = {
      csharp_enable_inlay_hints_for_implicit_object_creation = true,
      csharp_enable_inlay_hints_for_implicit_variable_types = true,
      csharp_enable_inlay_hints_for_lambda_parameter_types = true,
      dotnet_enable_inlay_hints_for_parameters = true,
      dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
      dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
    },
  },
})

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

-- Neovim already maps K (hover), grr (references), grn (rename), gra (code action),
-- gri (implementation), grt (type definition) and gO (symbols); only gd is added here
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = event.buf, desc = "Go to definition" })

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
    end
  end,
})

vim.keymap.set("n", "<leader>th", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = "Inlay hints" })

-- colour codes (Tailwind classes, hex strings) get a small swatch instead of a filled background
vim.lsp.document_color.enable(true, nil, { style = "virtual" })
