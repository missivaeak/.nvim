-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- vim.cmd("colorscheme tokyonight-day")

-- Use OSC 52 to forward yanks to the local (host) clipboard when connected
-- over SSH, since LazyVim only sets `clipboard=unnamedplus` for local sessions.
-- Requires the terminal (and tmux, if used) to support OSC 52.
if vim.env.SSH_TTY then
  local clipboard = { name = "OSC 52 (copy only)", copy = {}, paste = {} }
  for _, reg in ipairs({ "+", "*" }) do
    local contents = { {}, "v" }
    local copy = require("vim.ui.clipboard.osc52").copy(reg)
    clipboard.copy[reg] = function(lines, regtype)
      contents = { lines, regtype }
      copy(lines)
    end
    -- Keep internal pastes local so unsupported OSC 52 reads cannot block.
    -- Paste external text using the terminal's paste shortcut instead.
    clipboard.paste[reg] = function()
      return contents
    end
  end
  vim.g.clipboard = clipboard
  vim.opt.clipboard = "unnamedplus"
end

vim.lsp.config("wgsl-analyzer", {
  on_attach = function(client, bufnr)
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  end,
})
vim.lsp.enable("wgsl-analyzer")
-- vim.api.nvim_set_hl(0, "SidekickNormal", { fg = "#c0caf5", bg = "#1a1b26" })
-- vim.api.nvim_set_hl(0, "SidekickNormalFloat", { fg = "#c0caf5", bg = "#1a1b26" })
-- vim.api.nvim_set_hl(0, "SidekickBorder", { fg = "#1a1b26", bg = "#1a1b26" })
