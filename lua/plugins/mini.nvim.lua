return {
  "nvim-mini/mini.nvim",
  version = false,
  config = function()
    require("mini.files").setup({
      mappings = {
        close = "q",
        go_in = "<Right>",
        go_in_plus = "<S-Right>",
        go_out = "<Left>",
        go_out_plus = "<S-Left>",
        mark_goto = "'",
        mark_set = "m",
        reset = "<BS>",
        reveal_cwd = "@",
        show_help = "g?",
        synchronize = "=",
        trim_left = "<",
        trim_right = ">",
      },
    })
  end,
}
