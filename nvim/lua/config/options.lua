local opt = vim.opt

-- Settings
opt.encoding = 'utf-8' -- The encoding displayed
opt.termguicolors = true -- Enable truecolor rendering
opt.background = 'dark' -- Tell vim what the background color looks like
opt.number = true -- Always show line number.
opt.relativenumber = true -- Show the line number relative to the line with the cursor.
opt.tabstop = 2 -- Display 2 spaces for a tab.
opt.softtabstop = 2 -- How many columns the cursor moves right when you press <Tab>.
opt.shiftwidth = 2 -- Change the number of space characters inserted for indentation
opt.expandtab = true -- Converts tabs to spaces
opt.scrolloff = 999 -- A large value keeps the cursor near the screen center.
opt.cursorline = true -- Enable highlighting of the current line
opt.cursorcolumn = true -- Enable highlighting of the current column
opt.cc = '80,120' -- Setup a ruler at specific columns.
opt.showmatch = true -- Enable a special bracket highlighting while in insert mode.
opt.ignorecase = true -- Makes pattern matching case-insensitive.
opt.smartcase = true -- Case-insensitive unless the pattern contains uppercase letters.
opt.splitbelow = true -- Horizontal splits will automatically be below
opt.splitright = true -- Vertical splits will automatically be to the right.
opt.list = true -- Show hidden characters such as tab, trailing space.
opt.mouse = '' -- Disable mouse support.
opt.autoread = true -- Reload buffers automatically when AI tools change files on disk.
opt.history = 1000 -- Set the command-lines that you enter are remembered in a history table.
opt.listchars = 'tab:» ,trail:~,extends:→,precedes:←,nbsp:+' -- Makes :set list (visible whitespace) prettier.
opt.foldenable = true -- Enable folding by default.
opt.foldlevelstart = 99 -- Start with all folds open (99 is a high value that effectively opens all folds)
opt.foldmethod = 'expr' -- Use expression to determine folds
-- opt.foldexpr       = 'nvim_treesitter#foldexpr()'
opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()' -- Use treesitter for fold expression
opt.foldtext = '' -- Custom text to show for closed folds (empty string means default)
opt.fillchars = { -- Custom characters used for various UI elements
  foldopen = '', -- Character shown when fold is open
  foldclose = '', -- Character shown when fold is closed
  fold = ' ', -- Character used for fold filler
  foldsep = ' ', -- Character used for fold separator
  diff = '╱', -- Character used for diff filler
  eob = ' ', -- Character used for end of buffer
}
opt.smoothscroll = true -- Enable smooth scrolling
opt.wildmode = 'longest:full,full' -- Command-line completion mode
opt.virtualedit = 'block' -- Allow cursor to move where there is no text in visual block mode
opt.exrc = true -- Allow reading local .exrc/.nvimrc files for project-specific settings
opt.secure = true -- Disallow dangerous commands in local .exrc/.nvimrc files

vim.g.markdown_recommended_style = 0 -- Fix markdown indentation settings
