-- Default configuration for wpm-caret.nvim
local M = {}

M.defaults = {
  -- How long to show the floating window after typing stops (ms)
  window_timeout = 2000,

  -- How often to recalculate WPM (ms)
  calculation_interval = 500,

  -- Time window for WPM calculation (seconds)
  -- WPM is calculated based on keystrokes in this time window
  time_window = 5,

  -- Enable/disable the plugin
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

  -- Highlight group definitions
  -- Uses terminal colors for compatibility
  colors = {
    WpmSlow = { fg = "Red", bold = true },
    WpmMedium = { fg = "Yellow", bold = true },
    WpmFast = { fg = "Green", bold = true },
    WpmInsane = { fg = "Cyan", bold = true },
    WpmDefault = { fg = "White" },
  },

  -- Floating window options
  window = {
    -- Border style: "none", "single", "double", "rounded", "solid", "shadow", or false to disable
    border = "rounded",
    -- Offset from cursor position
    row_offset = -2,
    col_offset = 0,
  },
}

-- Current merged configuration
M.options = {}

--- Merge user config with defaults
---@param user_config table|nil
function M.setup(user_config)
  M.options = vim.tbl_deep_extend("force", {}, M.defaults, user_config or {})

  -- Ensure thresholds are sorted
  table.sort(M.options.thresholds, function(a, b)
    return a.wpm < b.wpm
  end)
end

--- Get current config
---@return table
function M.get()
  return M.options
end

return M
