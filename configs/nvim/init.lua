vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local opt = vim.opt
opt.number = true
opt.cursorline = true
opt.termguicolors = true
opt.background = 'dark'
opt.scrolloff = 10
opt.sidescrolloff = 8
opt.expandtab = true
opt.smarttab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.autoindent = true
opt.smartindent = true
opt.wrap = false
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.clipboard = 'unnamedplus'
opt.backup = false
opt.writebackup = false
opt.swapfile = false
opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 400
opt.completeopt = { 'menuone', 'noselect' }
opt.splitbelow = true
opt.splitright = true
opt.mouse = 'a'

local map = vim.keymap.set
map('n', '<leader>d', '"_d', { desc = 'Delete without yanking' })
map('n', 'x', '"_x', { desc = 'Delete character without yanking' })
map('n', '+', '<C-a>', { desc = 'Increment number' })
map('n', '-', '<C-x>', { desc = 'Decrement number' })
map('n', '<C-a>', 'ggVG', { desc = 'Select all' })
map('n', '<Tab>', '<cmd>tabnext<cr>', { silent = true })
map('n', '<S-Tab>', '<cmd>tabprevious<cr>', { silent = true })
map('n', 'ss', '<cmd>split<cr><C-w>w', { silent = true })
map('n', 'sv', '<cmd>vsplit<cr><C-w>w', { silent = true })
map('n', 'sh', '<C-w>h')
map('n', 'sj', '<C-w>j')
map('n', 'sk', '<C-w>k')
map('n', 'sl', '<C-w>l')
map('n', '<C-w><Left>', '<C-w><')
map('n', '<C-w><Right>', '<C-w>>')
map('n', '<C-w><Up>', '<C-w>+')
map('n', '<C-w><Down>', '<C-w>-')

vim.api.nvim_create_autocmd('InsertLeave', {
  callback = function() vim.opt_local.paste = false end,
})

local lazy_path = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazy_path) then
  local output = vim.fn.system({
    'git', 'clone', '--filter=blob:none', '--branch=stable',
    'https://github.com/folke/lazy.nvim.git', lazy_path,
  })
  if vim.v.shell_error ~= 0 then
    error('Could not install lazy.nvim:\n' .. output)
  end
end
opt.rtp:prepend(lazy_path)

require('lazy').setup({
  {
    'dracula/vim',
    name = 'dracula',
    lazy = false,
    priority = 1000,
    config = function()
      vim.g.dracula_colorterm = 0
      vim.cmd.colorscheme('dracula')
    end,
  },
  {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
      options = {
        theme = 'dracula',
        section_separators = { left = '', right = '' },
        component_separators = { left = '', right = '' },
      },
      sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch', 'diff' },
        lualine_c = { { 'filename', path = 1 } },
        lualine_x = { 'diagnostics', 'encoding', 'filetype' },
        lualine_y = { 'progress' },
        lualine_z = { 'location' },
      },
      tabline = {
        lualine_a = { 'buffers' },
        lualine_z = { 'tabs' },
      },
      extensions = { 'fugitive', 'oil' },
    },
  },
  { 'nvim-tree/nvim-web-devicons', lazy = true },
  { 'tpope/vim-fugitive', cmd = { 'Git', 'G' } },
  { 'tpope/vim-rhubarb', dependencies = { 'tpope/vim-fugitive' } },
  {
    'lewis6991/gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {},
  },
  {
    'stevearc/oil.nvim',
    cmd = 'Oil',
    keys = {
      { 'sf', '<cmd>Oil<cr>', desc = 'Open file browser' },
      { '-', '<cmd>Oil<cr>', desc = 'Open parent directory' },
    },
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = { view_options = { show_hidden = true } },
  },
  {
    'nvim-telescope/telescope.nvim',
    cmd = 'Telescope',
    dependencies = { 'nvim-lua/plenary.nvim' },
    keys = {
      { ';f', '<cmd>Telescope find_files<cr>', desc = 'Find files' },
      { ';r', '<cmd>Telescope live_grep<cr>', desc = 'Live grep' },
      { '\\', '<cmd>Telescope buffers<cr>', desc = 'Buffers' },
      { ';;', '<cmd>Telescope help_tags<cr>', desc = 'Help tags' },
    },
    opts = function()
      return {
        defaults = {
          mappings = { n = { q = require('telescope.actions').close } },
        },
      }
    end,
  },
  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    opts = { disable_filetype = { 'TelescopePrompt', 'vim' } },
  },
  {
    'L3MON4D3/LuaSnip',
    version = 'v2.*',
    build = 'make install_jsregexp',
  },
  {
    'hrsh7th/nvim-cmp',
    event = 'InsertEnter',
    dependencies = {
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-buffer',
      'L3MON4D3/LuaSnip',
      'onsails/lspkind.nvim',
    },
    config = function()
      local cmp = require('cmp')
      cmp.setup({
        snippet = {
          expand = function(args) require('luasnip').lsp_expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
        }),
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },
        }, {
          { name = 'buffer' },
        }),
        formatting = {
          format = require('lspkind').cmp_format({ mode = 'symbol_text', maxwidth = 50 }),
        },
      })
    end,
  },
  {
    'mason-org/mason-lspconfig.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'neovim/nvim-lspconfig',
      'hrsh7th/cmp-nvim-lsp',
    },
    config = function()
      local servers = { 'lua_ls', 'pyright', 'ts_ls', 'bashls', 'jsonls' }
      local capabilities = require('cmp_nvim_lsp').default_capabilities()

      local on_attach = function(_, bufnr)
        local function lsp_map(lhs, rhs, desc)
          map('n', lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
        end
        lsp_map('gD', vim.lsp.buf.declaration, 'Go to declaration')
        lsp_map('gd', vim.lsp.buf.definition, 'Go to definition')
        lsp_map('gi', vim.lsp.buf.implementation, 'Go to implementation')
        lsp_map('K', vim.lsp.buf.hover, 'Hover documentation')
        lsp_map('gr', vim.lsp.buf.references, 'References')
        lsp_map('<leader>rn', vim.lsp.buf.rename, 'Rename')
        lsp_map('<leader>ca', vim.lsp.buf.code_action, 'Code action')
        lsp_map('<leader>e', vim.diagnostic.open_float, 'Line diagnostics')
        lsp_map('<C-j>', function() vim.diagnostic.jump({ count = 1, float = true }) end, 'Next diagnostic')
        lsp_map('<leader>f', function() vim.lsp.buf.format({ async = false }) end, 'Format')
      end

      for _, server in ipairs(servers) do
        vim.lsp.config(server, {
          capabilities = capabilities,
          on_attach = on_attach,
        })
      end

      require('mason-lspconfig').setup({
        ensure_installed = servers,
        automatic_enable = servers,
      })
    end,
  },
}, {
  change_detection = { notify = false },
  checker = { enabled = false },
})

vim.diagnostic.config({
  underline = true,
  signs = true,
  severity_sort = true,
  virtual_text = { spacing = 4, prefix = '' },
  float = { border = 'rounded', source = true },
})
