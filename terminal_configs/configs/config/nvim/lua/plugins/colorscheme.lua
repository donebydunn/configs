return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  opts = {
    flavour = "mocha",
    transparent_background = true,
    -- Keep the editor transparent, but give neo-tree a solid panel background so
    -- filenames don't "fade into black" past their end (transparent_background
    -- otherwise leaves the tree with no background of its own).
    custom_highlights = function(colors)
      return {
        NeoTreeNormal = { bg = colors.mantle },
        NeoTreeNormalNC = { bg = colors.mantle },
        NeoTreeEndOfBuffer = { bg = colors.mantle },
        NeoTreeWinSeparator = { bg = colors.mantle, fg = colors.mantle },
      }
    end,
    integrations = {
      blink_cmp = true,
      gitsigns = true,
      neotree = true,
      treesitter = true,
      telescope = true,
      which_key = true,
      mason = true,
      native_lsp = { enabled = true },
    },
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    vim.cmd.colorscheme("catppuccin")
  end,
}
