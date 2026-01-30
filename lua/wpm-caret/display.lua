-- Floating window display for wpm-caret.nvim
local M = {}

local config = require("wpm-caret.config")
local calculator = require("wpm-caret.calculator")
local highlights = require("wpm-caret.highlights")

-- State
local float_win = nil
local float_buf = nil
local hide_timer = nil
local update_timer = nil
local last_wpm = 0
local last_message = nil

--- Create or get the floating buffer
---@return number buffer_id
local function get_or_create_buffer()
  if float_buf and vim.api.nvim_buf_is_valid(float_buf) then
    return float_buf
  end

  float_buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_option(float_buf, "bufhidden", "wipe")
  vim.api.nvim_buf_set_option(float_buf, "filetype", "wpm-caret")

  return float_buf
end

--- Calculate window position above cursor
---@return number row, number col
local function get_window_position()
  local cfg = config.get()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local row = cursor[1] - 1 -- 0-indexed
  local col = cursor[2]

  -- Get screen position
  local win_row = vim.fn.screenpos(0, cursor[1], cursor[2] + 1).row
  local win_col = vim.fn.screenpos(0, cursor[1], cursor[2] + 1).col

  -- Position above cursor
  local float_row = cfg.window.row_offset
  local float_col = cfg.window.col_offset

  return float_row, float_col
end

--- Show or update the floating window
---@param wpm number
---@param message string|nil
function M.show(wpm, message)
  local cfg = config.get()

  -- Don't show if below threshold and configured not to
  if not cfg.show_below_threshold and wpm < cfg.thresholds[1].wpm then
    M.hide()
    return
  end

  -- Build display text
  local text = string.format(" %d WPM ", wpm)
  if message then
    text = string.format(" %d WPM - %s ", wpm, message)
  end

  -- Get highlight group
  local hl_group = highlights.get_highlight_for_wpm(wpm)

  -- Create buffer if needed
  local buf = get_or_create_buffer()

  -- Set buffer content
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { text })

  -- Apply highlight to the entire line
  vim.api.nvim_buf_add_highlight(buf, -1, hl_group, 0, 0, -1)

  -- Calculate position
  local row, col = get_window_position()

  -- Check if border is enabled
  local border = cfg.window.border
  local has_border = border and border ~= "none" and border ~= false

  -- Adjust row offset: border adds 1 row of padding, so without border we need to compensate
  local adjusted_row = row
  if not has_border then
    adjusted_row = row + 1 -- Move up by 1 less since there's no border padding
  end

  -- Window options
  local win_opts = {
    relative = "cursor",
    row = adjusted_row,
    col = col,
    width = #text,
    height = 1,
    style = "minimal",
    focusable = false,
    zindex = 50,
  }

  -- Add border only if configured
  if has_border then
    win_opts.border = border
  end

  -- Create or update window
  if float_win and vim.api.nvim_win_is_valid(float_win) then
    vim.api.nvim_win_set_config(float_win, win_opts)
  else
    float_win = vim.api.nvim_open_win(buf, false, win_opts)
    vim.api.nvim_win_set_option(float_win, "winblend", 0)
  end

  -- Store for comparison
  last_wpm = wpm
  last_message = message

  -- Reset hide timer
  M.reset_hide_timer()
end

--- Hide the floating window
function M.hide()
  if float_win and vim.api.nvim_win_is_valid(float_win) then
    vim.api.nvim_win_close(float_win, true)
  end
  float_win = nil

  if float_buf and vim.api.nvim_buf_is_valid(float_buf) then
    vim.api.nvim_buf_delete(float_buf, { force = true })
  end
  float_buf = nil
end

--- Reset the auto-hide timer
function M.reset_hide_timer()
  local cfg = config.get()

  if hide_timer then
    vim.fn.timer_stop(hide_timer)
  end

  hide_timer = vim.fn.timer_start(cfg.window_timeout, function()
    vim.schedule(function()
      M.hide()
    end)
  end)
end

--- Update the display with current WPM
function M.update()
  local wpm = calculator.calculate_wpm()
  local message = highlights.get_message_for_wpm(wpm)
  M.show(wpm, message)
end

--- Start the update timer
function M.start_update_timer()
  local cfg = config.get()

  if update_timer then
    vim.fn.timer_stop(update_timer)
  end

  update_timer = vim.fn.timer_start(cfg.calculation_interval, function()
    vim.schedule(function()
      if calculator.get_keystroke_count() > 0 then
        M.update()
      end
    end)
  end, { ["repeat"] = -1 })
end

--- Stop the update timer
function M.stop_update_timer()
  if update_timer then
    vim.fn.timer_stop(update_timer)
    update_timer = nil
  end
end

--- Clean up all resources
function M.cleanup()
  M.stop_update_timer()

  if hide_timer then
    vim.fn.timer_stop(hide_timer)
    hide_timer = nil
  end

  M.hide()
end

return M
