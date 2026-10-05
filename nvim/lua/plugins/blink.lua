vim.pack.add({
  {
    src = "https://github.com/Saghen/blink.cmp",
    version = vim.version.range("*"),
  },
})

require("blink.cmp").setup({
  keymap = {
    preset = "default",
    -- completion menu open: accept the item; otherwise Copilot, then snippet jump, then a real <Tab>
    ["<Tab>"] = {
      "select_and_accept",
      function()
        local suggestion = require("copilot.suggestion")
        if suggestion.is_visible() then
          suggestion.accept()
          return true
        end
      end,
      "snippet_forward",
      "fallback",
    },
  },

  completion = {
    menu = {
      border = "rounded",
    },
    documentation = {
      auto_show = true,
      window = { border = "rounded" },
    },
  },

  sources = {
    default = { "lsp", "path", "buffer" },
  },
  fuzzy = {
    implementation = "prefer_rust",
  },
})
