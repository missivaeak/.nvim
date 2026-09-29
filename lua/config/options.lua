-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- vim.cmd("colorscheme tokyonight-day")

-- Use OSC 52 to forward yanks to the local (host) clipboard when connected
-- over SSH, since LazyVim only sets `clipboard=unnamedplus` for local sessions.
-- Requires the terminal (and tmux, if used) to support OSC 52.
if vim.env.SSH_TTY then
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = {
      ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
      ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
    },
  }
  vim.opt.clipboard = "unnamedplus"
end

vim.lsp.config("wgsl-analyzer", {
  on_attach = function(client, bufnr)
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  end,
})
vim.lsp.enable("wgsl-analyzer")
-- Enable Sidekick's Copilot-LSP-powered Next Edit Suggestions.
vim.g.sidekick_nes = true
-- vim.api.nvim_set_hl(0, "SidekickNormal", { fg = "#c0caf5", bg = "#1a1b26" })
-- vim.api.nvim_set_hl(0, "SidekickNormalFloat", { fg = "#c0caf5", bg = "#1a1b26" })
-- vim.api.nvim_set_hl(0, "SidekickBorder", { fg = "#1a1b26", bg = "#1a1b26" })
