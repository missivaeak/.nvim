return {
  "folke/tokyonight.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("tokyonight").setup({
      style = "day",
      styles = {
        comments = { italic = false }, -- Disable italics in comments
      },
      transparent = true,
      on_colors = function(colors)
        -- colors.terminal.bg_dark = '#000000'
        -- colors.terminal.terminal_black = '#000000'
        -- colors.terminal.fg = '#000000'
      end,
    })

    -- Load the colorscheme here.
    -- Like many other themes, this one has different styles, and you could load
    -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
  end,
}
