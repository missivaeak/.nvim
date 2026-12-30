return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      biome = {},
      wgsl_analyzer = {
        on_attach = function(_, bufnr)
          vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        end,
        settings = {
          ["wgsl-analyzer"] = { diagnostics = true },
        },
      },
    },
  },
}
