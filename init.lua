 --============================================================================
--  ROWOBIN'S NEOVIM CONFIG – LAZY.NVIM EDITION
--  With inline diagnostics (error‑lens) & AI assistant (DeepSeek/ChatGPT)
--  Fully commented for beginners
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1.  BOOTSTRAP LAZY.NVIM – installs itself and sets up the plugin system
-- ----------------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- use the latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath) -- add lazy.nvim to runtimepath

-- ----------------------------------------------------------------------------
-- 2.  GLOBAL EDITOR SETTINGS – behaviour, appearance, files
-- ----------------------------------------------------------------------------
local o = vim.opt      -- shorter alias for vim.opt
local g = vim.g        -- global variables
local map = vim.keymap.set
local api = vim.api

-- Lines & columns
o.number = true        -- show absolute line number
o.relativenumber = true -- show relative line numbers (helps with jumps)
o.cursorline = false   -- don't highlight current line (personal preference)
o.scrolloff = 10       -- keep 10 lines above/below cursor when scrolling
o.sidescrolloff = 10   -- keep 10 columns left/right of cursor
o.wrap = false         -- don't wrap long lines

-- Indentation
o.tabstop = 2          -- number of spaces a <Tab> counts for
o.shiftwidth = 2       -- spaces for each step of (auto)indent
o.softtabstop = 2      -- number of spaces <Tab> uses while editing
o.expandtab = true     -- convert tabs to spaces
o.smartindent = true   -- smart auto‑indenting
o.autoindent = true    -- copy indent from current line when starting a new line

-- Search
o.ignorecase = true    -- case insensitive search
o.smartcase = true     -- if search contains uppercase, become case sensitive
o.hlsearch = false     -- don't highlight search matches (reduces noise)
o.incsearch = true     -- show matches while typing

-- Appearance
o.termguicolors = true -- enable 24‑bit RGB colours (requires terminal support)
o.signcolumn = "yes"   -- always show the sign column (for diagnostic icons, git signs)
o.showmatch = true     -- briefly jump to matching bracket when inserting one
o.showmode = true      -- show current mode in command line (-- INSERT --)

-- Files & backups
o.backup = false       -- no backup files
o.writebackup = false  -- no backup before overwriting
o.swapfile = false     -- no swap files
o.autoread = true      -- automatically read file when changed outside Neovim
o.autowrite = false    -- don't automatically write files

-- Behaviour
o.hidden = true        -- keep buffers open in background (allow unsaved buffers)
o.backspace = "indent,eol,start" -- allow backspace over everything in insert mode
o.autochdir = false    -- don't auto change directory to current file's dir
o.iskeyword:append("-") -- treat dash as part of a word (e.g. my-variable)
o.path:append("**")    -- find files recursively with :find
o.mouse = "a"          -- enable mouse support in all modes
o.clipboard:append("unnamedplus") -- use system clipboard for yank/paste
o.modifiable = true    -- allow buffer modification
o.encoding = "UTF-8"   -- set encoding

-- Leader key (space)
g.mapleader = " "      -- <leader> is the main prefix for custom keymaps
g.maplocalleader = " " -- local leader (used in plugins, same here)

-- ----------------------------------------------------------------------------
-- 3.  CORE KEYMAPS – not related to plugins, pure Neovim actions
-- ----------------------------------------------------------------------------
-- Center screen after search jumps
map("n", "n", "nzz", { desc = "Next search result (centered)" })
map("n", "N", "Nzz", { desc = "Prev search result (centered)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Page up (centered)" })
map("n", "gg", "ggzz", { desc = "Go to top (centered)" })
map("n", "G", "Gzz", { desc = "Go to bottom (centered)" })

-- Split management
map("n", "<leader>sv", ":vsplit<CR>", { desc = "Split vertically" })
map("n", "<leader>sh", ":split<CR>", { desc = "Split horizontally" })
map("n", "<C-Up>", ":resize +2<CR>", { desc = "Increase window height" })
map("n", "<C-Down>", ":resize -2<CR>", { desc = "Decrease window height" })
map("n", "<C-Left>", ":vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "<C-Right>", ":vertical resize +2<CR>", { desc = "Increase window width" })

-- Window navigation (using <leader> + vim‑directional keys)
map("n", "<leader>h", "<C-w>h", { desc = "Focus left window" })
map("n", "<leader>l", "<C-w>l", { desc = "Focus right window" })
map("n", "<leader>j", "<C-w>j", { desc = "Focus bottom window" })
map("n", "<leader>k", "<C-w>k", { desc = "Focus top window" })

-- Move lines up/down (Alt + arrow) in normal and visual mode
map("n", "<A-Down>", ":m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-Up>", ":m .-2<CR>==", { desc = "Move line up" })
map("v", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
map("v", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })

-- Keep visual selection after indenting (visual mode)
map("v", "<", "<gv", { desc = "Indent left and reselect" })
map("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Quickly edit this init.lua file
map("n", "<leader>rc", ":e $MYVIMRC<CR>", { desc = "Edit Neovim config" })

-- Copy absolute path of current file to clipboard
map("n", "<leader>pa", function()
  local path = vim.fn.expand("%:p") -- full path
  vim.fn.setreg("+", path)          -- copy to system clipboard
  print("File: " .. path)
end, { desc = "Copy file path" })

-- Simple auto‑pair for brackets and quotes (insert mode)
-- A more robust solution is to use a plugin like nvim-autopairs
local function map_pair(open, close)
  vim.keymap.set("i", open, open .. close .. "<Left>", { noremap = true })
end
map_pair("(", ")")
map_pair("[", "]")
map_pair("{", "}")
map_pair('"', '"')
map_pair("'", "'")

-- ----------------------------------------------------------------------------
-- 4.  PLUGIN SPECIFICATION – using lazy.nvim
--     Each plugin is a table with optional `opts`, `config`, `keys`, etc.
-- ----------------------------------------------------------------------------
require("lazy").setup({
  -- NOTE: lazy.nvim automatically manages loading, cloning, updating

  -- ====== APPEARANCE & UTILITIES ======

  -- Gruvbox colour scheme – a classic, comfortable dark theme
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,        -- load this very early
    config = function()
      vim.cmd.colorscheme("gruvbox")
      vim.opt.background = "dark"
      -- Optional: transparent background (depends on terminal)
      vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
      vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
      vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
    end,
  },

  -- File explorer with tree view
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" }, -- icons
    keys = {
      { "<leader>tt", ":NvimTreeToggle<CR>", desc = "Toggle file tree" },
    },
    config = function()
      require("nvim-tree").setup()
      -- Auto close nvim-tree when it's the last window
      vim.api.nvim_create_autocmd("BufEnter", {
        nested = true,
        callback = function()
          if #vim.api.nvim_list_wins() == 1 and require("nvim-tree.utils").is_nvim_tree_buf() then
            vim.cmd("quit")
          end
        end,
      })
    end,
  },

  -- Markdown preview and rendering in buffer (like GitHub)
  {
    "OXY2DEV/markview.nvim",
    ft = "markdown",        -- only load for markdown files
    config = function()
      require("markview").setup()
    end,
  },

  -- ====== TREESITTER – better syntax highlighting and parsing ======
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",   -- runs `:TSUpdate` after install/update
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = {
          "c", "lua", "vim", "vimdoc", "javascript",
          "typescript", "python", "rust", "go", "html", "css"
        },
        auto_install = true,      -- automatically install missing parsers
        highlight = { enable = true },
      })
    end,
  },

  -- ====== LSP & DIAGNOSTICS ======

  -- LSP client configuration (core)
  { "neovim/nvim-lspconfig" },

  -- Installer for LSP servers, linters, formatters
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",   -- refresh registry
    config = function()
      require("mason").setup()
    end,
  },

  -- Bridge between mason and lspconfig – automatically install & configure LSPs
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "neovim/nvim-lspconfig", "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls", "tsserver", "pyright", "rust_analyzer", "gopls",
        },
        automatic_installation = true,
      })
    end,
  },

  -- Error lens – show diagnostic messages inline at the end of the line
--[[  {

url = "git@github.com:chrisgrieser/nvim-error-lens.git",
 event = "BufReadPost",    -- load after entering a buffer
    config = function()
      require("error-lens").setup({
        enabled = true,
        severity = vim.diagnostic.severity.INFO, -- show all levels
      })
      -- Turn off virtual text (error‑lens replaces it)
      vim.diagnostic.config({ virtual_text = false })
    end,
  },]]--

  -- ====== AI ASSISTANT (DeepSeek / ChatGPT) ======
  -- Requires API key from https://platform.deepseek.com/
  -- Set environment variable DEEPSEEK_API_KEY in your shell
  {
    "Robitx/gp.nvim",
    config = function()
      require("gp").setup({
        -- Use DeepSeek's OpenAI‑compatible endpoint (free)
        providers = {
          openai = {
            endpoint = "https://api.deepseek.com/v1/chat/completions",
            api_key = os.getenv("DEEPSEEK_API_KEY"), -- read from env
          },
        },
        default_command_agent = "ChatGPT",  -- name of the provider to use
      })

      -- Keymaps for AI
      local map = vim.keymap.set
      map({ "n", "v" }, "<leader>gp", ":GpChatNew<CR>", { desc = "New AI chat" })
      map({ "n", "v" }, "<leader>gr", ":GpChatRespond<CR>", { desc = "Get AI response" })
      map("n", "<leader>gs", ":GpStop<CR>", { desc = "Stop AI generation" })
    end,
  },

  -- ====== OPTIONAL AUTOCOMPLETION (recommended) ======
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",    -- LSP source
      "hrsh7th/cmp-buffer",      -- buffer words
      "hrsh7th/cmp-path",        -- filesystem paths
      "L3MON4D3/LuaSnip",        -- snippet engine
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args) require("luasnip").lsp_expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },
})

-- ----------------------------------------------------------------------------
-- 5.  LSP SETUP & DIAGNOSTIC KEYMAPS (outside lazy, applies globally)
-- ----------------------------------------------------------------------------
-- on_attach function: common keymaps when LSP attaches to a buffer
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

-- Use mason-lspconfig to automatically set up each server with on_attach
local lspconfig = require("lspconfig")
require("mason-lspconfig").setup_handlers({
  -- The default handler runs for every installed server
  function(server_name)
    lspconfig[server_name].setup({ on_attach = on_attach })
  end,
})

-- Special override for lua_ls: tell it not to warn about vim global
lspconfig.lua_ls.setup({
  on_attach = on_attach,
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
    },
  },
})

-- Diagnostic keymaps (work without LSP)
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic details" })

-- Diagnostic config (virtual_text off because error‑lens handles it)
vim.diagnostic.config({
  virtual_text = false,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
})

-- ----------------------------------------------------------------------------
-- 6.  MISC AUTOCMDS & FILE TYPE DETECTION
-- ----------------------------------------------------------------------------
-- Treat *.shtml files as HTML
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*.shtml",
  callback = function() vim.bo.filetype = "html" end,
})

-- ----------------------------------------------------------------------------
-- 7.  DONE – END OF CONFIG
-- ----------------------------------------------------------------------------
print("Neovim config loaded with lazy.nvim!")
