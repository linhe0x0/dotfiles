return {
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    opts = {
      indent = {
        enabled = true,
        char = '│',
        only_scope = false,
        only_current = false,
      },
      scope = {
        enabled = true,
      },
      input = {
        enabled = true,
      },
      terminal = {},
    },
    keys = {
      {
        '<C-/>',
        function()
          require('snacks').terminal()
        end,
        desc = 'Toggle Terminal',
        mode = { 'n', 't' },
      },
      {
        '<C-_>',
        function()
          require('snacks').terminal()
        end,
        desc = 'which_key_ignore',
        mode = { 'n', 't' },
      },
    },
  },
}
