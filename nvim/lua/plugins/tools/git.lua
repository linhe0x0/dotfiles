return {
  {
    'lewis6991/gitsigns.nvim',
    event = 'VeryLazy',
    config = function()
      require('gitsigns').setup({
        on_attach = function(bufnr)
          local function map(mode, lhs, rhs, opts)
            opts = vim.tbl_extend('force', { noremap = true, silent = true }, opts or {})
            vim.api.nvim_buf_set_keymap(bufnr, mode, lhs, rhs, opts)
          end

          map('n', ']c', "&diff ? ']c' : '<cmd>Gitsigns next_hunk<CR>'", { expr = true })
          map('n', '[c', "&diff ? '[c' : '<cmd>Gitsigns prev_hunk<CR>'", { expr = true })

          -- Review hunks changed by AI tools directly in the buffer.
          map(
            'n',
            '<leader>ghp',
            '<cmd>Gitsigns preview_hunk_inline<CR>',
            { desc = 'Preview hunk inline' }
          )
          map('n', '<leader>ghb', '<cmd>Gitsigns blame_line<CR>', { desc = 'Blame line' })
          map('n', '<leader>ghd', '<cmd>Gitsigns diffthis<CR>', { desc = 'Diff this buffer' })
        end,
      })
    end,
  },
  {
    'sindrets/diffview.nvim',
    event = 'VeryLazy',
    cmd = { 'DiffviewOpen', 'DiffviewClose', 'DiffviewToggleFiles', 'DiffviewFocusFiles' },
  },
}
