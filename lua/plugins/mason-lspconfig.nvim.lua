return {
  "mason-org/mason-lspconfig.nvim",
  dependencies = {
    "mason-org/mason.nvim",
    "neovim/nvim-lspconfig",
  },
  config = function()
    require("mason-lspconfig").setup({
      ensure_installed = {
        "wgsl_analyzer",
      },
    })

    local lspconfig = require("lspconfig")

    lspconfig.wgsl_analyzer.setup({
      capabilities = require("cmp_nvim_lsp").default_capabilities(),
      settings = {
        ["wgsl-analyzer"] = {
          diagnostics = true,
        },
      },
    })
  end,
}
