return {
  {
    "mfussenegger/nvim-dap",
    -- Extend the launch and attach profiles from LazyVim's TypeScript extra.
    opts = function()
      local dap = require("dap")
      local tsx = vim.fn.stdpath("data") .. "/debug-tools/node_modules/.bin/tsx"
      for _, ft in ipairs({ "typescript", "typescriptreact", "javascript", "javascriptreact" }) do
        local profiles = dap.configurations[ft]
        if ft:match("^typescript") and vim.fn.executable(tsx) == 1 then
          for _, profile in ipairs(profiles) do
            if profile.runtimeExecutable == "ts-node" and vim.fn.executable("ts-node") == 0 then
              profile.runtimeExecutable = tsx
            end
          end
        end
        table.insert(profiles, {
          name = "Launch via npm script",
          type = "pwa-node",
          request = "launch",
          cwd = "${workspaceFolder}",
          runtimeExecutable = "npm",
          runtimeArgs = { "run", "dev" },
          sourceMaps = true,
          skipFiles = { "<node_internals>/**" },
        })
      end
    end,
  },
}
