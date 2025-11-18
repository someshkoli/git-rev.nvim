# git-rev.nvim

A Neovim plugin for working with git revisions.

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "someshkoli/git-rev.nvim",
  config = function()
    require("git-rev").setup({
      -- your configuration options here
    })
  end
}
```

Using [packer.nvim](https://github.com/wbthomason/packer.nvim):

```lua
use {
  "someshkoli/git-rev.nvim",
  config = function()
    require("git-rev").setup({
      -- your configuration options here
    })
  end
}
```

## Configuration

```lua
require("git-rev").setup({
  -- Add configuration options here
})
```

## Usage

### Commands

#### `:GitDiscard`

Discard git changes on the current line or a range of lines.

```vim
" Discard changes on current line
:GitDiscard

" Discard changes on lines 10-20
:10,20GitDiscard

" Discard changes on visual selection (in visual mode)
:'<,'>GitDiscard
```

#### `:GitDiscardFile`

Discard all git changes in the current file.

```vim
:GitDiscardFile
```

### Lua API

You can also use the Lua API directly:

```lua
local git_rev = require("git-rev")

-- Discard current line
git_rev.discard_current_line()

-- Discard specific line range
git_rev.git_discard(10, 20)

-- Discard visual selection
git_rev.discard_visual_selection()

-- Discard entire file
git_rev.discard_file()
```

### Key Mappings

You can set up custom key mappings in your configuration:

```lua
-- Discard current line
vim.keymap.set('n', '<leader>gd', function()
  require('git-rev').discard_current_line()
end, { desc = 'Git discard current line' })

-- Discard visual selection
vim.keymap.set('v', '<leader>gd', function()
  require('git-rev').discard_visual_selection()
end, { desc = 'Git discard selection' })

-- Discard entire file
vim.keymap.set('n', '<leader>gD', function()
  require('git-rev').discard_file()
end, { desc = 'Git discard file' })
```

### Features

- Discard changes on current line
- Discard changes on a range of lines
- Discard changes on visual selection
- Discard all changes in current file
- Confirmation prompts before discarding changes
- Works with any file in a git repository

## License

MIT