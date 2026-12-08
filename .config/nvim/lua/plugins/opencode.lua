return {
  'NickvanDyke/opencode.nvim',
  keys = {
    {
      '<leader>o',
      function()
        require('opencode').toggle()
      end,
      desc = 'Toggle OpenCode',
      mode = { 'n', 't' },
    },
  },
}
