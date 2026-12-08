-- Set leader key to Space
vim.g.mapleader = ' '

local keymap = vim.keymap

-- ============================================================================
-- GENERAL KEYBINDS
-- ============================================================================

--- Number Operations
-- <leader>+ : Increment number under cursor
-- <leader>- : Decrement number under cursor
keymap.set('n', '<leader>+', '<C-a>', { desc = 'Increment number' })
keymap.set('n', '<leader>-', '<C-x>', { desc = 'Decrement number' })

--- File Permissions
-- <leader>x : Make current file executable (chmod +x)
keymap.set('n', '<leader>x', '<cmd>!chmod +x %<CR>', { silent = true, desc = 'Make file executable' })

-- ============================================================================
-- NAVIGATION
-- ============================================================================

--- Vertical Navigation (with centering)
-- <C-d> : Page down and center cursor
-- <C-u> : Page up and center cursor
keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Page down (centered)' })
keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Page up (centered)' })

--- Search Navigation (with centering)
-- n : Next search result (centered)
-- N : Previous search result (centered)
keymap.set('n', 'n', 'nzzzv', { desc = 'Next search result (centered)' })
keymap.set('n', 'N', 'Nzzzv', { desc = 'Previous search result (centered)' })

--- Line Movement
-- J (visual) : Move selected lines down
-- K (visual) : Move selected lines up
-- J (normal) : Join lines without moving cursor
keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move line down' })
keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move line up' })
keymap.set('n', 'J', 'mzJ`z', { desc = 'Join lines (keep cursor)' })

--- Paste Operations
-- <leader>p (visual) : Paste without yanking replaced text (paste over selection)
keymap.set('x', '<leader>p', [["_dP]], { desc = 'Paste without yank' })

--- Terminal Mode Navigation
-- Allow tmux-navigator to work in terminal mode
-- <C-h> : Navigate left from terminal
-- <C-j> : Navigate down from terminal
-- <C-k> : Navigate up from terminal
-- <C-l> : Navigate right from terminal
-- <C-\> : Navigate to previous from terminal
keymap.set('t', '<C-h>', '<cmd>TmuxNavigateLeft<cr>', { desc = 'Navigate left (terminal)' })
keymap.set('t', '<C-j>', '<cmd>TmuxNavigateDown<cr>', { desc = 'Navigate down (terminal)' })
keymap.set('t', '<C-k>', '<cmd>TmuxNavigateUp<cr>', { desc = 'Navigate up (terminal)' })
keymap.set('t', '<C-l>', '<cmd>TmuxNavigateRight<cr>', { desc = 'Navigate right (terminal)' })
keymap.set('t', '<C-\\>', '<cmd>TmuxNavigatePrevious<cr>', { desc = 'Navigate previous (terminal)' })

-- ============================================================================
-- TELESCOPE (Fuzzy Finder)
-- ============================================================================
-- <C-p>     : Find files (respects .gitignore)
-- <leader>s : Live grep (search string in working directory)
-- <leader>f : Grep string under cursor in working directory
keymap.set('n', '<C-p>', '<cmd>Telescope find_files<cr>', { desc = 'Find files' })
keymap.set('n', '<leader>s', '<cmd>Telescope live_grep<cr>', { desc = 'Live grep' })
keymap.set('n', '<leader>f', '<cmd>Telescope grep_string<cr>', { desc = 'Grep string under cursor' })

-- ============================================================================
-- FILE EXPLORER (NvimTree)
-- ============================================================================
-- <leader>e : Focus file explorer
keymap.set('n', '<leader>e', '<cmd>NvimTreeFocus<cr>', { desc = 'Focus file explorer' })

-- ============================================================================
-- LSP KEYBINDS
-- ============================================================================
-- These are set up via autocmd when LSP attaches to a buffer
-- See: M.setup_lsp_keymaps() function below

local M = {}

--- Setup LSP keymaps when LSP attaches to buffer
--- This function is called from init.lua in the LspAttach autocmd
M.setup_lsp_keymaps = function(bufnr)
  local opts = { buffer = bufnr }

  -- Navigation
  -- gD : Go to declaration
  -- gd : Go to definition
  -- gi : Go to implementation
  -- gr : Show references
  keymap.set('n', 'gD', vim.lsp.buf.declaration, vim.tbl_extend('force', opts, { desc = 'Go to declaration' }))
  keymap.set('n', 'gd', vim.lsp.buf.definition, vim.tbl_extend('force', opts, { desc = 'Go to definition' }))
  keymap.set('n', 'gi', vim.lsp.buf.implementation, vim.tbl_extend('force', opts, { desc = 'Go to implementation' }))
  keymap.set('n', 'gr', vim.lsp.buf.references, vim.tbl_extend('force', opts, { desc = 'Show references' }))

  -- Documentation
  -- K : Show hover documentation
  keymap.set('n', 'K', vim.lsp.buf.hover, vim.tbl_extend('force', opts, { desc = 'Show hover documentation' }))

  -- Code Actions
  -- <C-k>       : Show signature help
  -- <space>rn   : Rename symbol
  -- <space>ca   : Code actions
  keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, vim.tbl_extend('force', opts, { desc = 'Signature help' }))
  keymap.set('n', '<space>rn', vim.lsp.buf.rename, vim.tbl_extend('force', opts, { desc = 'Rename symbol' }))
  keymap.set(
    { 'n', 'v' },
    '<space>ca',
    vim.lsp.buf.code_action,
    vim.tbl_extend('force', opts, { desc = 'Code action' })
  )

  -- Diagnostics
  -- [d : Go to previous diagnostic
  -- ]d : Go to next diagnostic
  keymap.set('n', '[d', vim.diagnostic.goto_prev, vim.tbl_extend('force', opts, { desc = 'Previous diagnostic' }))
  keymap.set('n', ']d', vim.diagnostic.goto_next, vim.tbl_extend('force', opts, { desc = 'Next diagnostic' }))
end

return M

-- ============================================================================
-- PLUGIN-SPECIFIC KEYBINDS (defined in their respective plugin files)
-- ============================================================================
--
-- OPENCODE (lua/plugins/opencode.lua):
--   <leader>o   : Toggle OpenCode (opens terminal on the right)
--
-- HARPOON (lua/plugins/harpoon.lua):
--   <leader>a   : Add file to harpoon
--   <C-e>       : Toggle harpoon quick menu
--   <leader>1   : Navigate to harpoon file 1
--   <leader>2   : Navigate to harpoon file 2
--   <leader>3   : Navigate to harpoon file 3
--   <leader>4   : Navigate to harpoon file 4
--
-- SNACKS (lua/plugins/snacks.lua):
--   <leader>gg  : Open Lazygit
--   <leader>gb  : Git browse (open in browser)
--   <C-`>       : Toggle terminal
--   <leader>ip  : Preview image
--
-- MD-VIEW (lua/plugins/md-view.lua):
--   <leader>m   : Open markdown preview (browser, live updates, one tab per file)
--
-- WHICH-KEY (lua/plugins/which-key.lua):
--   <leader>?   : Show buffer local keymaps
--
-- TMUX NAVIGATOR (lua/plugins/tmux-navigathor.lua):
--   <C-h>       : Navigate left (Tmux/Vim/Terminal)
--   <C-j>       : Navigate down (Tmux/Vim/Terminal)
--   <C-k>       : Navigate up (Tmux/Vim/Terminal)
--   <C-l>       : Navigate right (Tmux/Vim/Terminal)
--   <C-\>       : Navigate to previous (Tmux/Vim/Terminal)
--
-- COMMENT (lua/plugins/comment.lua):
--   <C-c>       : Toggle line comment
--
-- LUASNIP (lua/plugins/snippets.lua):
--   <C-s>e      : Expand snippet
--   <C-s>;      : Jump forward in snippet
--   <C-s>,      : Jump backward in snippet
--   <C-E>       : Change choice in snippet
--
-- NVIM-CMP (lua/plugins/lsp/lspconfig.lua):
--   <C-k>       : Select previous item
--   <C-j>       : Select next item
--   <C-Space>   : Trigger completion
--   <C-e>       : Close completion menu
--   <CR>        : Confirm selection
--
-- TELESCOPE (lua/plugins/telescope.lua) - Internal mappings:
--   <C-k>       : Move to previous result (insert mode)
--   <C-j>       : Move to next result (insert mode)
--
-- ============================================================================
