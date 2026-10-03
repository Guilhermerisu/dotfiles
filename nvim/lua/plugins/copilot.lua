vim.pack.add({
  { src = "https://github.com/zbirenbaum/copilot.lua" },
})

require("copilot").setup({
  suggestion = {
    enabled = true,
    auto_trigger = true,
    keymap = {
      -- <Tab> is handled in blink.lua so it can fall back to snippet jumps
      accept = false,
    },
  },
  panel = { enabled = false },
})
