return {
  {
    'echasnovski/mini.nvim',
    event = 'VeryLazy',
    config = function()
      require('mini.comment').setup({
        options = {
          ignore_blank_line = true,
          start_of_line = false,
        },
        mappings = {
          comment = 'gc',
          comment_line = 'gcc',
          comment_visual = 'gc',
          textobject = 'gc',
        },
        keys = {
          { '<leader>c', 'gcc', desc = 'Toggle comment on current line', remap = true },
        },
      })

      require('mini.surround').setup({
        mappings = {
          add = 'gsa',
          delete = 'gsd',
          find = 'gsf',
          find_left = 'gsF',
          highlight = 'gsh',
          replace = 'gsr',
          update_n_lines = 'gsn',
          suffix_last = 'l',
          suffix_next = 'n',
        },
      })

      local pairs = require('mini.pairs')
      pairs.setup()

      -- In Markdown files, expand ``` into a fenced code block.
      local open = pairs.open
      pairs.open = function(pair, neigh_pattern)
        local o = pair:sub(1, 1)
        local line = vim.api.nvim_get_current_line()
        local cursor = vim.api.nvim_win_get_cursor(0)
        local before = line:sub(1, cursor[2])
        if o == '`' and vim.bo.filetype == 'markdown' and before:match('^%s*``') then
          return '`\n```' .. vim.api.nvim_replace_termcodes('<up>', true, true, true)
        end
        return open(pair, neigh_pattern)
      end
    end,
  },
}
