return {
  -- Default mappings are exactly <C-h/j/k/l> -> :TmuxNavigate*; load eagerly so
  -- they exist before first keypress and pair with the tmux is_vim detection.
  { "christoomey/vim-tmux-navigator", lazy = false },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
    },
  },
  { "echasnovski/mini.pairs", event = "InsertEnter", opts = {} },
}
