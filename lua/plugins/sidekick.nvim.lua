return {
  {
    "folke/sidekick.nvim",
    opts = {
      cli = {
        win = {
          keys = {
            files = false,
            back_to_editor = {
              "<c-a>",
              "blur",
              mode = "nt",
              desc = "Focus previous window",
            },
            send_file = {
              "<c-f>",
              function(t)
                require("sidekick.cli").send({ msg = "{file}" })
              end,
              mode = "t",
              desc = "Send current file",
            },
          },
        },
        tools = {
          codex = {},
        },
      },
    },
    keys = {
      {
        "<c-a>",
        function()
          local state = require("sidekick.cli.state")
          local codex
          for _, candidate in ipairs(state.get({ name = "codex", installed = true })) do
            if not candidate.external then
              codex = candidate
              break
            end
          end
          if not codex then
            vim.notify("Sidekick: Codex CLI is not installed", vim.log.levels.ERROR)
            return
          end
          vim.schedule(function()
            state.attach(codex, { show = true, focus = true })
          end)
        end,
        mode = "n",
        desc = "Open Sidekick Codex",
      },
      {
        "<leader>AA",
        function()
          require("sidekick.cli").toggle({ name = "codex", focus = true })
        end,
        desc = "Sidekick Toggle Codex",
      },
      {
        "<leader>af",
        function()
          require("sidekick.cli").send({ msg = "{file}" })
        end,
        desc = "Sidekick Send File",
      },
      {
        "<leader>at",
        function()
          require("sidekick.cli").send({ msg = "{this}" })
        end,
        mode = { "n", "x" },
        desc = "Sidekick Send File and Line",
      },
    },
  },
}
