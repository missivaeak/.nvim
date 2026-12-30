return {
  {
    "mfussenegger/nvim-dap",
    optional = true,
    config = function()
      local dap = require("dap")

      local js_debug_path = vim.fn.stdpath("data") .. "/mason/packages/js-debug-adapter"
      local js_debug_server = js_debug_path .. "/js-debug/src/dapDebugServer.js"

      -- Register the adapter once per unique port
      if not dap.adapters["pwa-node"] then
        require("dap").adapters["pwa-node"] = {
          type = "server",
          host = "localhost",
          port = "${port}",
          executable = {
            command = "node",
            args = { js_debug_server, "${port}" },
          },
        }
      end

      -- Alias so both names work
      dap.adapters["node"] = dap.adapters["pwa-node"]

      local js_config = {
        -- Attach to an already-running Node process
        {
          name = "Attach to process",
          type = "pwa-node",
          request = "attach",
          processId = require("dap.utils").pick_process,
          cwd = "${workspaceFolder}",
        },
        -- Launch current file with ts-node / tsx (whichever is available)
        {
          name = "Launch TypeScript file",
          type = "pwa-node",
          request = "launch",
          runtimeExecutable = "node",
          runtimeArgs = function()
            -- Prefer tsx (faster), fall back to ts-node
            if vim.fn.executable("tsx") == 1 then
              return { "--import", "tsx" }
            else
              return { "-r", "ts-node/register" }
            end
          end,
          args = { "${file}" },
          sourceMaps = true,
          cwd = "${workspaceFolder}",
          skipFiles = { "<node_internals>/**" },
          resolveSourceMapLocations = {
            "${workspaceFolder}/**",
            "!**/node_modules/**",
          },
        },
        -- Launch with npm/pnpm scripts (useful for Next.js dev etc.)
        {
          name = "Launch via npm script",
          type = "pwa-node",
          request = "launch",
          cwd = "${workspaceFolder}",
          runtimeExecutable = "npm",
          runtimeArgs = { "run", "dev" },
          sourceMaps = true,
          skipFiles = { "<node_internals>/**" },
        },
      }

      for _, ft in ipairs({ "typescript", "typescriptreact", "javascript", "javascriptreact" }) do
        dap.configurations[ft] = js_config
      end
    end,
  },
}
