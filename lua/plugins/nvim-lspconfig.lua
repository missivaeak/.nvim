return {
  "neovim/nvim-lspconfig",
  opts = function()
    local lspconfig = require("lspconfig")

    lspconfig.wgsl_analyzer.setup({
      on_attach = function(client, bufnr)
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
      end,
      settings = {
        ["wgsl-analyzer"] = {},
      },
    })

    lspconfig.biome.setup({})
  end,
}
