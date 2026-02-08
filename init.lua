-- Welcome to Rowobin's Neovim config that chisom cloned and converted

-- Lines and columns
vim.opt.number = true				                  -- show line number
vim.opt.relativenumber = true			            -- show relative line number
vim.opt.cursorline =  false			              -- highlight cursor line
vim.opt.scrolloff =  10				                -- keep 10 lines above/below cursor
vim.opt.sidescrolloff = 10			              -- keep 10 columns left/right of cursor
vim.opt.wrap = false				                  -- don't wrap lines

-- Indentation
vim.opt.tabstop = 2				                    -- tab width
vim.opt.shiftwidth = 2				                -- indent width
vim.opt.softtabstop = 2				                -- soft tab stop
vim.opt.expandtab = true			                -- use spaces instead of tabs
vim.opt.smartindent = true			              -- smart auto-indenting
vim.opt.autoindent = true			                -- copy indent from current line

-- search settings
vim.opt.ignorecase = true                     -- case insensitive search
vim.opt.smartcase = true                      -- case sensitive if uppercase in search
vim.opt.hlsearch = false                      -- don't highlight search results
vim.opt.incsearch = true                      -- enable incremental search

-- Visual settings
vim.opt.termguicolors = true                  -- enable 24-bit colors
vim.opt.signcolumn = "yes"                     -- don't show sign colum
vim.opt.showmatch = true                      -- highlight matching brackets
vim.opt.showmode = true                       -- show mode in command line

-- File handling
vim.opt.backup = false                        -- don't create backup files
vim.opt.writebackup = false                   -- don't create backup before writing
vim.opt.swapfile = false                      -- don't create swap files
vim.opt.autoread = true                       -- auto reload files changed outside vim
vim.opt.autowrite = false                     -- don't autosave

-- Behavior settings
vim.opt.hidden = true                         -- allow hidden buffers
vim.opt.backspace = "indent,eol,start"        -- better backspace behavior
vim.opt.autochdir = false                     -- don't autochange directory
vim.opt.iskeyword:append("-")                 -- treat dash as part of word
vim.opt.path:append("**")                     -- include subdirectories in search
vim.opt.mouse = "a"                           -- enable mouse support
vim.opt.clipboard:append("unnamedplus")       -- use system clipboard
vim.opt.modifiable = true                     -- allow buffer modification
vim.opt.encoding = "UTF-8"                    -- set enconding

-- Key mappings
vim.g.mapleader = " "

-- Center screen when jumping
vim.keymap.set("n", "n", "nzz", { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "Nzz", { desc = "Previous search result (centered)" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
vim.keymap.set("n", "gg", "ggzz", { desc = "Go to first line (centered)" })
vim.keymap.set("n", "G", "Gzz", { desc = "Go to last line (centered)" })

-- Splitting and rezising
vim.keymap.set("n", "<leader>sv", ":vsplit<CR>", { desc = "Split window vertically" })
vim.keymap.set("n", "<leader>sh", ":split<CR>", { desc = "Split window horizontally" })
vim.keymap.set("n", "<C-Up>", ":resize +2<CR>", { desc = "Increase window height" })
vim.keymap.set("n", "<C-Down>", ":resize -2<CR>", { desc = "Decrease window height" })
vim.keymap.set("n", "<C-Left>", ":vertical resize -2<CR>", { desc = "Decrease window width" })
vim.keymap.set("n", "<C-Right>", ":vertical resize +2<CR>", { desc = "Increase window width" })

-- Window navigation
vim.keymap.set("n", "<leader>h", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<leader>l", "<C-w>l", { desc = "Move to right window" })
vim.keymap.set("n", "<leader>j", "<C-w>j", { desc = "Move to bottom window" })
vim.keymap.set("n", "<leader>k", "<C-w>k", { desc = "Move to top window" })

-- Move lines up/down
vim.keymap.set("n", "<A-Down>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-Up>", ":m .-2<CR>==", { desc = "Move line up" })
vim.keymap.set("v", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
vim.keymap.set("v", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })

-- Indentation in visual mode
vim.keymap.set("v", "<", "<gv", { desc = "Indent left and reselect" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Config editing
vim.keymap.set("n", "<leader>rc", ":e ~/.config/nvim/init.lua<CR>", { desc = "Open configuration file" })

-- Copy file path
vim.keymap.set("n", "<leader>pa", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  print("file:", path)
end)

-- Auto-pair "";'';();[];{}
local function map_pair(open, close)
  vim.keymap.set("i", open, open .. close .. "<Left>", { noremap = true })
end
map_pair("(", ")")
map_pair("[", "]")
map_pair("{", "}")
map_pair('"', '"')
map_pair("'", "'")


-- External plugins
require("packer").startup(function(use)
  use "nvim-tree/nvim-tree.lua"
  use "OXY2DEV/markview.nvim"
  use "ellisonleao/gruvbox.nvim"
  use "nvim-treesitter/nvim-treesitter"

  -- 🔍 LSP + diagnostics
  use "neovim/nvim-lspconfig"
end)

-- nvim-tree: File explorer
require("nvim-tree").setup({})

-- Auto-close when file explorer is last window
vim.api.nvim_create_autocmd("BufEnter", {
  nested = true,
  callback = function()
    if #vim.api.nvim_list_wins() == 1 and require("nvim-tree.utils").is_nvim_tree_buf() then
      vim.cmd "quit"
    end
  end
})
vim.keymap.set("n", "<leader>tt", ":NvimTreeToggle<CR>", { desc = "Toggle file tree" })
vim.keymap.set("n", "<leader>ff", ":find ", { desc = "Find file" })                  

-- File type associations
vim.api.nvim_create_autocmd({"BufRead", "BufNewFile"}, {
  pattern = {"*.shtml"},
  callback = function()
    vim.bo.filetype = "html"
  end,
})

-- LSP diagnostics (errors, warnings, hints)
vim.diagnostic.config({
  virtual_text = false,      -- inline text OFF by default
  signs = true,              -- icons in the gutter
  underline = true,          -- underline the problem
  update_in_insert = false,  -- don't yell while typing
  severity_sort = true,
})

-- Toggle inline diagnostics
vim.keymap.set("n", "<leader>td", function()
  local current = vim.diagnostic.config().virtual_text
  vim.diagnostic.config({ virtual_text = not current })
end, { desc = "Toggle inline diagnostics" })

vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show error under cursor" })

-- gruvbox: Theme
vim.cmd.colorscheme("gruvbox")
--vim.g.gruvbox_contrast_light = "hard"   -- optional: adjust contrast
vim.o.background = "dark"              -- important: tells gruvbox to use light variant

-- Transparent background
vim.api.nvim_set_hl(0, "Normal", {bg = "none"})
vim.api.nvim_set_hl(0, "NormalNC", {bg = "none"})
vim.api.nvim_set_hl(0, "EndOfBuffer", {bg = "none"})
vim.api.nvim_set_hl(0, "SignColumn", {bg = "none"})
vim.api.nvim_set_hl(0, "CursorLine", {bg = "none"})
vim.api.nvim_set_hl(0, "StatusLine", {bg = "none"})
vim.api.nvim_set_hl(0, "StatusLineNC", {bg = "none"})

-- Lua language server
local lspconfig = require("lspconfig")

lspconfig.lua_ls.setup({
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" }, -- stop yelling about vim
      },
    },
  },
})


-- =========================
-- LSP SETUP
-- =========================
local lspconfig = require("lspconfig")

-- Shared keymaps when LSP attaches
local on_attach = function(_, bufnr)
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
  end

  map("n", "gd", vim.lsp.buf.definition, "Go to definition")
  map("n", "gr", vim.lsp.buf.references, "Find references")
  map("n", "K", vim.lsp.buf.hover, "Hover documentation")
  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
end

------For TYpescript------
lspconfig.tsserver.setup({
  on_attach = on_attach,
})

----For PYTHON------
lspconfig.pyright.setup({
  on_attach = on_attach,
})

-----FOR RUST-----------
lspconfig.rust_analyzer.setup({
  on_attach = on_attach,
})

------FOR GO-------
lspconfig.gopls.setup({
  on_attach = on_attach,
})




