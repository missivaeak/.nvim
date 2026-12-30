local root = vim.fn.fnamemodify(vim.fn.stdpath("data"), ":h") .. "/nvim-local-completion"
local fork = root .. "/cursortab.nvim"
-- The custom checkout supports a second model and the SweepNES command.
local dual = vim.fn.isdirectory(fork) == 1
local go = root .. "/go/bin/go"

local function at_line_end()
  return vim.api.nvim_win_get_cursor(0)[2] == #vim.api.nvim_get_current_line()
end

local function accept_suggestion()
  local cursortab = require("cursortab")
  return (at_line_end() or (dual and cursortab.is_sweep_nes_active())) and cursortab.accept()
end

return {
  {
    "cursortab/cursortab.nvim",
    dir = dual and fork or nil,
    lazy = false,
    main = "cursortab",
    build = "cd server && " .. (vim.fn.executable(go) == 1 and vim.fn.shellescape(go) or "go") .. " build",
    opts = {
      state_dir = dual and vim.fn.stdpath("state") .. "/cursortab-dual-models" or nil,
      keymaps = {
        accept = false,
        partial_accept = false,
        trigger = false,
      },
      behavior = { enabled_modes = { "insert" } },
      provider = {
        type = "inline",
        url = "http://127.0.0.1:17861",
        context_size = 1024,
        max_tokens = 64,
      },
      nes_provider = dual and {
        type = "sweep",
        url = "http://127.0.0.1:17862",
        context_size = 1024,
        max_tokens = 512,
        completion_timeout = 30000,
        completion_path = "/v1/completions",
      } or nil,
    },
    config = function(_, opts)
      if not dual and vim.fn.executable("systemctl") == 1 and vim.fn.filereadable(root .. "/qwen.gguf") == 1 then
        vim.system({ "systemctl", "--user", "start", "nvim-completion.service" }, {}, function(result)
          if result.code ~= 0 then
            vim.schedule(function()
              vim.notify(result.stderr, vim.log.levels.WARN)
            end)
          end
        end)
      end
      require("cursortab").setup(opts)
      if not dual then
        return
      end
      vim.keymap.set("n", "<C-n>", "<cmd>SweepNES<cr>", {
        silent = true,
        desc = "Request Sweep next edit suggestion",
      })
    end,
  },
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      if dual then
        opts.keymap["<C-n>"] = {
          function()
            vim.cmd.SweepNES()
            return true
          end,
        }
      end
      opts.keymap["<Tab>"] = {
        LazyVim.cmp.map({ "snippet_forward" }),
        accept_suggestion,
        "fallback",
      }
    end,
  },
  {
    "folke/sidekick.nvim",
    opts = { nes = { enabled = false } },
    keys = dual and {
      {
        "<Tab>",
        function()
          return accept_suggestion() and "" or "<Tab>"
        end,
        mode = "n",
        expr = true,
        desc = "Accept or jump to AI suggestion",
      },
    } or nil,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        copilot = { enabled = false }, -- Mason can auto-enable installed servers.
      },
    },
  },
}
