-- Highlight group management for wpm-caret.nvim
local M = {}

local config = require("wpm-caret.config")

--- Setup highlight groups based on configuration
function M.setup()
  local colors = config.get().colors

  for name, opts in pairs(colors) do
    -- Build highlight command options
    local hl_opts = {}

    if opts.fg then
      hl_opts.fg = opts.fg
    end
    if opts.bg then
      hl_opts.bg = opts.bg
    end
    if opts.bold then
      hl_opts.bold = true
    end
    if opts.italic then
      hl_opts.italic = true
    end

    -- Set the highlight group
    vim.api.nvim_set_hl(0, name, hl_opts)
  end
end

--- Get the appropriate highlight group for a given WPM
---@param wpm number
---@return string highlight_group
function M.get_highlight_for_wpm(wpm)
  local thresholds = config.get().thresholds
  local highlight = "WpmDefault"

  for _, threshold in ipairs(thresholds) do
    if wpm >= threshold.wpm then
      highlight = threshold.color
    else
      break
    end
  end

  return highlight
end

--- Get the congratulation message for a given WPM
---@param wpm number
---@return string|nil message
function M.get_message_for_wpm(wpm)
  local thresholds = config.get().thresholds
  local message = nil

  for _, threshold in ipairs(thresholds) do
    if wpm >= threshold.wpm then
      message = threshold.message
    else
      break
    end
  end

  return message
end

return M
