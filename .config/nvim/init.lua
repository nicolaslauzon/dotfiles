local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Example using a list of specs with the default options
vim.g.mapleader = ' ' -- Make sure to set `mapleader` before lazy so your mappings are correct

require('lazy').setup({
  { import = 'plugins' },
  { import = 'plugins.lsp' },
})

require('theboss.core.options')
local keybinds = require('theboss.core.keybinds')

local autocmd = vim.api.nvim_create_autocmd

local augroup = vim.api.nvim_create_augroup
local TheBossGroup = augroup('TheBoss', {})

autocmd('LspAttach', {
  group = TheBossGroup,
  callback = function(e)
    keybinds.setup_lsp_keymaps(e.buf)
  end,
})
