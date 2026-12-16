return {
  {
    'zbirenbaum/copilot.lua',
    event = { 'BufReadPost' },
    cmd = 'Copilot',
    config = function()
      require('copilot').setup({
        nes = {
          enabled = false,
        },
        panel = {
          enabled = false,
        },
        suggestion = {
          enabled = true,
          auto_trigger = true,
          hide_during_completion = false,
          keymap = {
            accept = '<C-\\>',
            next = '<M-]>',
            prev = '<M-[>',
            dismiss = '<C-]>',
          },
        },
        should_attach = function()
          if string.match(vim.fs.basename(vim.api.nvim_buf_get_name(0)), '^%.env.*') then
            return false
          end

          return true
        end,
      })
    end,
  },
}
