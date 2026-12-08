return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    { "mason-org/mason.nvim", config = true },
    "mason-org/mason-lspconfig.nvim",
  },
  config = function()
    -- Diagnostics presentation
    vim.diagnostic.config({
      severity_sort = true,
      float = { border = "rounded", source = true },
      virtual_text = { spacing = 2, prefix = "●" },
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = "",
          [vim.diagnostic.severity.WARN] = "",
          [vim.diagnostic.severity.INFO] = "",
          [vim.diagnostic.severity.HINT] = "",
        },
      },
    })

    -- Completion capabilities from blink.cmp (lazy-loads blink on demand)
    local capabilities = vim.lsp.protocol.make_client_capabilities()
    local ok_blink, blink = pcall(require, "blink.cmp")
    if ok_blink then
      capabilities = blink.get_lsp_capabilities(capabilities)
    end
    vim.lsp.config("*", { capabilities = capabilities })

    -- Per-server overrides (merged onto nvim-lspconfig base configs)
    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          diagnostics = { globals = { "vim" } },
          workspace = { checkThirdParty = false },
        },
      },
    })
    vim.lsp.config("pyright", {
      settings = {
        python = { analysis = { typeCheckingMode = "basic", autoSearchPaths = true } },
      },
    })
    vim.lsp.config("ruff", {
      on_attach = function(client)
        -- Let pyright own hover; ruff handles lint/format only
        client.server_capabilities.hoverProvider = false
      end,
    })

    -- Buffer-local keymaps on attach
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
      callback = function(event)
        local function nmap(keys, fn, desc)
          vim.keymap.set("n", keys, fn, { buffer = event.buf, desc = "LSP: " .. desc })
        end
        nmap("gd", "<cmd>Telescope lsp_definitions<cr>", "Goto definition")
        nmap("gr", "<cmd>Telescope lsp_references<cr>", "References")
        nmap("gI", "<cmd>Telescope lsp_implementations<cr>", "Goto implementation")
        nmap("gy", "<cmd>Telescope lsp_type_definitions<cr>", "Type definition")
        nmap("K", vim.lsp.buf.hover, "Hover")
        nmap("gK", vim.lsp.buf.signature_help, "Signature help")
        nmap("<leader>cr", vim.lsp.buf.rename, "Rename")
        nmap("<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
        nmap("]d", function() vim.diagnostic.jump({ count = 1 }) end, "Next diagnostic")
        nmap("[d", function() vim.diagnostic.jump({ count = -1 }) end, "Prev diagnostic")
        vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action,
          { buffer = event.buf, desc = "LSP: Code action" })
      end,
    })

    -- Install + auto-enable servers
    require("mason-lspconfig").setup({
      ensure_installed = {
        "pyright", "ruff", "gopls", "terraformls",
        "lua_ls", "yamlls", "bashls", "marksman", "sqls",
      },
      automatic_enable = true,
    })
  end,
}
