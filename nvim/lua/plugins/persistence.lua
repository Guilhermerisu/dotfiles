vim.pack.add({
  { src = "https://github.com/folke/persistence.nvim" },
})

-- one session per working directory, saved on exit (and enables the dashboard's "Restore Session")
local persistence = require("persistence")
persistence.setup()

-- a reboot kills nvim without a normal exit, so also save as you work, with the same checks
-- persistence uses on exit: only while active, after startup, and with at least one real file
-- open (so the dashboard never overwrites a good session with an empty one)
local function has_file_buffer()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= "" then
      return true
    end
  end
  return false
end

vim.api.nvim_create_autocmd({ "BufEnter", "FocusLost" }, {
  callback = function()
    if persistence.active() and vim.v.vim_did_enter == 1 and has_file_buffer() then
      persistence.save()
    end
  end,
})

-- tmux-resurrect restarts nvim as `PERSISTENCE_RESTORE=1 nvim` (see tmux.conf):
-- reopen this directory's session in that case
vim.api.nvim_create_autocmd("VimEnter", {
  nested = true,
  callback = function()
    if vim.env.PERSISTENCE_RESTORE and vim.fn.argc() == 0 then
      vim.env.PERSISTENCE_RESTORE = nil
      persistence.load()
    end
  end,
})
