local function at_line_end()
  return vim.api.nvim_win_get_cursor(0)[2] == #vim.api.nvim_get_current_line()
end

local function accept_suggestion()
	local cursortab = require("cursortab")
	return (cursortab.is_sweep_nes_active() or at_line_end()) and cursortab.accept()
end

return {
  {
    dir = vim.fn.fnamemodify(vim.fn.stdpath("data"), ":h") .. "/nvim-local-completion/cursortab.nvim",
    main = "cursortab",
    build = "cd server && go build",
    opts = {
      state_dir = vim.fn.stdpath("state") .. "/cursortab-dual-models",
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
      nes_provider = {
        type = "sweep",
        url = "http://127.0.0.1:17862",
        context_size = 1024,
        max_tokens = 512,
        completion_timeout = 30000,
        completion_path = "/v1/completions",
      },
    },
    config = function(_, opts)
      require("cursortab").setup(opts)
      vim.keymap.set("n", "<C-n>", "<cmd>SweepNES<cr>", {
        silent = true,
        desc = "Request Sweep next edit suggestion",
      })
    end,
  },
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      opts.keymap["<C-n>"] = {
        function()
          vim.cmd.SweepNES()
          return true
        end,
      }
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
    keys = {
      {
        "<Tab>",
        function()
          return accept_suggestion() and "" or "<Tab>"
        end,
        mode = "n",
        expr = true,
        desc = "Accept or jump to AI suggestion",
      },
    },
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
