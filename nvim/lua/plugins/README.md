# Neovim Plugin Configuration Structure

This configuration follows a **hybrid strategy** combining functional grouping with single-plugin files for complex setups.

## Directory Structure

```
lua/plugins/
├── coding/              # Code editing and completion
│   ├── ai.lua          # copilot.lua inline suggestions
│   ├── completion.lua  # blink.cmp
│   ├── editing.lua     # mini.nvim
│   └── formatting.lua  # conform.nvim
├── editor/              # Editor enhancements
│   ├── diagnostics.lua # trouble.nvim
│   ├── filetree.lua    # neo-tree + window-picker
│   ├── fzf.lua         # fzf-lua
│   ├── markdown.lua    # render-markdown.nvim
│   ├── navigation.lua  # which-key, flash, vim-illuminate
│   ├── tools.lua       # vim-easy-align
│   └── treesitter.lua  # treesitter + treesitter-context
├── tools/               # Utility tools
│   ├── git.lua         # gitsigns + diffview
│   └── misc.lua        # snacks.nvim (indent, scope, input, terminal)
├── ui/                  # User interface
│   ├── bufferline.lua  # bufferline
│   ├── misc.lua        # nui.nvim, nvim-web-devicons
│   ├── notify.lua      # noice + nvim-notify
│   └── statusline.lua  # lualine
├── colorscheme.lua      # solarized-osaka
├── init.lua             # Spec imports
└── lsp.lua              # LSP configuration (lspconfig, mason, harper, gopls, vtsls, ...)
```

## Organization Principles

### Independent Files (Complex/Important Plugins)
- `lsp.lua` - LSP configuration (complex setup)
- `colorscheme.lua` - Color scheme configuration

### Functional Grouping (Related Plugins)
Plugins are grouped by functionality in subdirectories:

- **coding/**: All code editing, completion, and AI-related plugins
- **editor/**: Editor enhancement features like navigation, search, diagnostics
- **ui/**: User interface components (statusline, bufferline, notifications)
- **tools/**: Utility tools like git integration
