return {
  'christoomey/vim-tmux-navigator',
  cmd = {
    'TmuxNavigateLeft',
    'TmuxNavigateDown',
    'TmuxNavigateUp',
    'TmuxNavigateRight',
    'TmuxNavigatePrevious',
  },
  keys = {
    -- Normal mode navigation
    { '<c-h>', '<cmd><C-U>TmuxNavigateLeft<cr>', mode = 'n' },
    { '<c-j>', '<cmd><C-U>TmuxNavigateDown<cr>', mode = 'n' },
    { '<c-k>', '<cmd><C-U>TmuxNavigateUp<cr>', mode = 'n' },
    { '<c-l>', '<cmd><C-U>TmuxNavigateRight<cr>', mode = 'n' },
    { '<c-\\>', '<cmd><C-U>TmuxNavigatePrevious<cr>', mode = 'n' },
    -- Terminal mode navigation (for lazygit, terminal, etc.)
    { '<c-h>', '<cmd>TmuxNavigateLeft<cr>', mode = 't' },
    { '<c-j>', '<cmd>TmuxNavigateDown<cr>', mode = 't' },
    { '<c-k>', '<cmd>TmuxNavigateUp<cr>', mode = 't' },
    { '<c-l>', '<cmd>TmuxNavigateRight<cr>', mode = 't' },
    { '<c-\\>', '<cmd>TmuxNavigatePrevious<cr>', mode = 't' },
  },
}
