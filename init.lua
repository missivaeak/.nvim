-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin/biome"

require("conform").setup({
  formatters_by_ft = {
    json = { "biome" },
    jsonc = { "biome" },
  },
  formatters = {
    biome = {
      -- Use the absolute path to the Mason binary
      command = mason_bin,

      -- Prevents searching for local node_modules
      -- Note: In latest conform, 'require_cwd' is inside the formatter table
      require_cwd = false,

      -- Standard Biome arguments
      args = { "format", "--stdin-file-path", "$FILENAME" },
    },
  },
})
