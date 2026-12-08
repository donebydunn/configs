-- In-buffer markdown rendering (no browser). Renders headings, code blocks,
-- tables, checkboxes, etc. inline; shows raw markup on the cursor line / in insert mode.
-- Toggle manually with :RenderMarkdown toggle
return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    ft = { "markdown" },
    opts = {},
  },
}
