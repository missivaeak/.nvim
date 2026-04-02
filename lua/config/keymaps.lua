-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local map = vim.keymap.set
map("i", "jj", "<Esc>", { noremap = false })
map("i", "<Home>", "<C-o>^")
map("n", "<Home>", "^")
map("n", "<Leader>e", function()
  local MiniFiles = require("mini.files")
  local buffer_name = vim.api.nvim_buf_get_name(0)
  local in_starter = buffer_name:find("ministarter") ~= nil

  if in_starter then
    MiniFiles.open()
    MiniFiles.reveal_cwd()
    return
  end

  local _ = MiniFiles.close() or MiniFiles.open(buffer_name, false)
  vim.schedule(MiniFiles.reveal_cwd)
end, { desc = "Explore files" })
