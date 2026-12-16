return {
  {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = { 'markdown' },
    opts = {
      code = {
        sign = false,
        width = 'block',
        right_pad = 1,
      },
      heading = {
        sign = false,
        icons = {},
        backgrounds = {},
      },
      checkbox = {
        enabled = true,
      },
      latex = {
        enabled = false,
      },
    },
    config = function(_, opts)
      require('render-markdown').setup(opts)

      local Snacks = require('snacks')
      Snacks.toggle({
        name = 'Render Markdown',
        get = require('render-markdown').get,
        set = require('render-markdown').set,
      }):map('<leader>um')
    end,
  },
}
