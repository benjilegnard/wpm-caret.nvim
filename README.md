# wpm-caret.nvim

A Neovim plugin that displays your typing speed (WPM) in a floating window above the caret, with configurable congratulation messages and colors based on speed thresholds.

## Features

- Real-time WPM calculation displayed above your cursor
- Configurable speed thresholds with custom messages
- Color-coded display based on typing speed
- Auto-hide after configurable timeout
- Terminal color support for compatibility

## Requirements

- Neovim 0.7+

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "benjilegnard/wpm-caret.nvim",
  config = function()
    require("wpm-caret").setup()
  end,
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "benjilegnard/wpm-caret.nvim",
  config = function()
    require("wpm-caret").setup()
  end,
}
```

## Configuration

```lua
require("wpm-caret").setup({
  -- How long to show the floating window after typing stops (ms)
  window_timeout = 2000,

  -- How often to recalculate WPM (ms)
  calculation_interval = 500,

  -- Time window for WPM calculation (seconds)
  time_window = 5,

  -- Enable/disable the plugin on startup
  enabled = true,

  -- Show WPM even when below first threshold
  show_below_threshold = true,

  -- Thresholds for congratulation messages and colors
  -- Must be sorted by wpm ascending
  thresholds = {
    { wpm = 30, message = "Getting started!", color = "WpmSlow" },
    { wpm = 60, message = "Nice pace!", color = "WpmMedium" },
    { wpm = 90, message = "On fire!", color = "WpmFast" },
    { wpm = 120, message = "Incredible!", color = "WpmInsane" },
  },

  -- Highlight group definitions (uses terminal colors)
  colors = {
    WpmSlow = { fg = "Red", bold = true },
    WpmMedium = { fg = "Yellow", bold = true },
    WpmFast = { fg = "Green", bold = true },
    WpmInsane = { fg = "Cyan", bold = true },
    WpmDefault = { fg = "White" },
  },

  -- Floating window options
  window = {
    -- Border style: "single", "double", "rounded", "solid", "shadow"
    -- Set to "none" or false to disable border
    border = "rounded",
    row_offset = -2,    -- Vertical offset from cursor
    col_offset = 0,     -- Horizontal offset from cursor
  },
})
```

## Commands

| Command | Description |
|---------|-------------|
| `:WpmCaretEnable` | Enable WPM tracking |
| `:WpmCaretDisable` | Disable WPM tracking |
| `:WpmCaretToggle` | Toggle WPM tracking |
| `:WpmCaretReset` | Reset WPM counter |

## API

```lua
local wpm_caret = require("wpm-caret")

-- Check if enabled
wpm_caret.is_enabled()

-- Get current WPM
wpm_caret.get_wpm()

-- Enable/disable/toggle
wpm_caret.enable()
wpm_caret.disable()
wpm_caret.toggle()

-- Reset counter
wpm_caret.reset()
```

## How WPM is Calculated

The plugin uses the standard formula where 5 characters equals 1 word. It tracks keystrokes within a configurable time window (default 5 seconds) and calculates:

```
WPM = (characters / 5) * (60 / elapsed_seconds)
```

## License

MIT
