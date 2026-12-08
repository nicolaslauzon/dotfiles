return {
  -- Core LaTeX plugin - provides compilation, navigation, text objects, and more
  {
    'lervag/vimtex',
    lazy = false, -- VimTeX should not be lazy loaded
    ft = { 'tex', 'bib' },
    
    init = function()
      -- Use Evince as PDF viewer
      vim.g.vimtex_view_method = 'general'
      vim.g.vimtex_view_general_viewer = 'evince'
      
      -- Compiler settings - use latexmk for automatic compilation
      vim.g.vimtex_compiler_method = 'latexmk'
      vim.g.vimtex_compiler_latexmk = {
        options = {
          '-pdf',
          '-shell-escape',
          '-verbose',
          '-file-line-error',
          '-synctex=1',
          '-interaction=nonstopmode',
        }
      }
      
      -- Quickfix settings - automatically open on compilation errors
      vim.g.vimtex_quickfix_mode = 1
      vim.g.vimtex_quickfix_open_on_warning = 0
      
      -- Enable concealment for a cleaner look (optional)
      vim.g.vimtex_syntax_conceal = {
        accents = 1,
        ligatures = 1,
        cites = 1,
        fancy = 1,
        spacing = 0,
        greek = 1,
        math_bounds = 0,
        math_delimiters = 1,
        math_fracs = 1,
        math_super_sub = 1,
        math_symbols = 1,
        sections = 0,
        styles = 1,
      }
      
      -- Disable overfull/underfull warnings
      vim.g.vimtex_quickfix_ignore_filters = {
        'Underfull',
        'Overfull',
      }
      
      -- Enable folding (optional)
      vim.g.vimtex_fold_enabled = 0
      
      -- Table of contents settings
      vim.g.vimtex_toc_config = {
        name = 'TOC',
        layers = { 'content', 'todo', 'include' },
        split_width = 30,
        todo_sorted = 0,
        show_help = 1,
        show_numbers = 1,
      }
    end,
    
    config = function()
      -- LaTeX-specific keybindings
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'tex',
        callback = function()
          local opts = { buffer = true, silent = true }
          
          -- Compilation
          vim.keymap.set('n', '<leader>ll', '<cmd>VimtexCompile<CR>', 
            vim.tbl_extend('force', opts, { desc = 'LaTeX: Toggle compile' }))
          vim.keymap.set('n', '<leader>lc', '<cmd>VimtexClean<CR>', 
            vim.tbl_extend('force', opts, { desc = 'LaTeX: Clean aux files' }))
          vim.keymap.set('n', '<leader>lv', '<cmd>VimtexView<CR>', 
            vim.tbl_extend('force', opts, { desc = 'LaTeX: View PDF' }))
          
          -- Navigation
          vim.keymap.set('n', '<leader>lt', '<cmd>VimtexTocOpen<CR>', 
            vim.tbl_extend('force', opts, { desc = 'LaTeX: Open TOC' }))
          
          -- Information
          vim.keymap.set('n', '<leader>li', '<cmd>VimtexInfo<CR>', 
            vim.tbl_extend('force', opts, { desc = 'LaTeX: Info' }))
          vim.keymap.set('n', '<leader>ls', '<cmd>VimtexStatus<CR>', 
            vim.tbl_extend('force', opts, { desc = 'LaTeX: Status' }))
          
          -- Word count
          vim.keymap.set('n', '<leader>lw', '<cmd>VimtexCountWords<CR>', 
            vim.tbl_extend('force', opts, { desc = 'LaTeX: Word count' }))
          
          -- Errors
          vim.keymap.set('n', '<leader>le', '<cmd>VimtexErrors<CR>', 
            vim.tbl_extend('force', opts, { desc = 'LaTeX: Show errors' }))
          
          -- Formatting
          vim.keymap.set('n', '<leader>lf', function()
            require('conform').format({ async = false, lsp_fallback = true })
          end, vim.tbl_extend('force', opts, { desc = 'LaTeX: Format document' }))
        end,
      })
    end,
  },

  -- Note: TeXLab and LTeX LSP servers are configured in lsp/lspconfig.lua
  -- This keeps all LSP configuration in one place and avoids deprecation warnings

  -- VimTeX completion source for nvim-cmp
  {
    'micangl/cmp-vimtex',
    ft = { 'tex', 'bib' },
    dependencies = { 'hrsh7th/nvim-cmp', 'lervag/vimtex' },
    config = function()
      -- Add vimtex source to nvim-cmp
      local cmp = require('cmp')
      local config = cmp.get_config()
      table.insert(config.sources, { name = 'vimtex' })
      cmp.setup(config)
    end,
  },
}
