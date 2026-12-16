return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    event = { 'BufReadPre', 'BufNewFile' },
    priority = 900,
    config = function()
      require('nvim-treesitter').setup()

      require('nvim-treesitter').install({
        'bash',
        'css',
        'go',
        'html',
        'json',
        'lua',
        'markdown',
        'markdown_inline',
        'rust',
        'tsx',
        'typescript',
        'vim',
        'vimdoc',
        'yaml',
      })

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter_setup', { clear = true }),
        callback = function()
          if pcall(vim.treesitter.start) then
            vim.bo.syntax = ''
          end
        end,
      })

      vim.keymap.set({ 'n', 'x' }, '<C-space>', function()
        vim.treesitter.incremental_selection.init_selection()
      end, { desc = 'Increment selection' })
      vim.keymap.set('x', '<bs>', function()
        vim.treesitter.incremental_selection.node_decremental()
      end, { desc = 'Decrement selection' })
      vim.keymap.set('x', '<C-space>', function()
        vim.treesitter.incremental_selection.node_incremental()
      end, { desc = 'Increment selection' })
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter-context',
    event = 'VeryLazy',
    opts = {
      enable = true,
      mode = 'cursor',
      max_lines = 3,
      separator = '-',
      trim_scope = 'outer',
    },
  },
}
