-- nvim-treesitter MAIN branch (required for Neovim 0.12+; master does not support 0.12).
-- Highlighting is provided by Neovim core via vim.treesitter.start(); this plugin ships
-- the compatible queries + parser install/update tooling. Does NOT support lazy-loading.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup()

      -- Install parsers (async; no-op if already present).
      ts.install({
        "python", "go", "gomod", "gowork", "hcl", "terraform",
        "sql", "lua", "luadoc", "yaml", "json", "bash",
        "markdown", "markdown_inline", "vim", "vimdoc",
        "gitcommit", "diff", "regex",
      })

      -- Enable highlighting + experimental indentation per buffer.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
        callback = function()
          if pcall(vim.treesitter.start) then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
      })
      local sel = require("nvim-treesitter-textobjects.select").select_textobject
      local map = vim.keymap.set
      map({ "x", "o" }, "af", function() sel("@function.outer", "textobjects") end, { desc = "a function" })
      map({ "x", "o" }, "if", function() sel("@function.inner", "textobjects") end, { desc = "inner function" })
      map({ "x", "o" }, "ac", function() sel("@class.outer", "textobjects") end, { desc = "a class" })
      map({ "x", "o" }, "ic", function() sel("@class.inner", "textobjects") end, { desc = "inner class" })
      map({ "x", "o" }, "aa", function() sel("@parameter.outer", "textobjects") end, { desc = "a parameter" })
      map({ "x", "o" }, "ia", function() sel("@parameter.inner", "textobjects") end, { desc = "inner parameter" })
    end,
  },
}
