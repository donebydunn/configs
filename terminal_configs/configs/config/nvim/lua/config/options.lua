local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.termguicolors = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = true
opt.linebreak = true -- wrap at word boundaries, not mid-word

-- Indentation (2-space default; language files can override)
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Persistence
opt.undofile = true
opt.swapfile = false

-- UI / completion
opt.completeopt = "menu,menuone,noselect"
opt.updatetime = 200
opt.timeoutlen = 400
opt.pumheight = 10

-- Folds open by default (LSP/treesitter provide foldexpr later)
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Disable unused language providers (silences checkhealth noise)
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0
