vim.pack.add({
  { src = "https://github.com/stevearc/conform.nvim" },
})

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    css = { "prettier" },
    html = { "prettier" },
    json = { "prettier" },
    cs = { "csharpier" },
    python = { "ruff_format" },
    sql = { "sql_formatter" },
  },

  formatters = {
    -- workflow_database is SQL Server
    sql_formatter = { prepend_args = { "--language", "tsql" } },
  },

  format_on_save = {
    timeout_ms = 2000,
    lsp_format = "fallback",
  },
})
