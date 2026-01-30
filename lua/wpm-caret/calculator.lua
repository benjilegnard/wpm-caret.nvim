-- WPM calculation logic for wpm-caret.nvim
local M = {}

local config = require("wpm-caret.config")

-- Store keystroke timestamps
-- Each entry is a timestamp in milliseconds
local keystrokes = {}

-- Characters that count as word boundaries
local word_boundaries = " \t\n.,;:!?()[]{}\"'`"

-- Track characters for word counting
local char_count = 0
local word_count = 0
local last_char_was_boundary = true

--- Record a keystroke
---@param char string|nil The character typed (optional, for word detection)
function M.record_keystroke(char)
  local now = vim.loop.hrtime() / 1000000 -- Convert to milliseconds

  table.insert(keystrokes, now)

  -- Track word boundaries for more accurate WPM
  if char then
    char_count = char_count + 1
    local is_boundary = word_boundaries:find(char, 1, true) ~= nil

    if is_boundary and not last_char_was_boundary then
      word_count = word_count + 1
    end
    last_char_was_boundary = is_boundary
  end

  -- Cleanup old keystrokes
  M.cleanup_old_keystrokes()
end

--- Remove keystrokes older than the time window
function M.cleanup_old_keystrokes()
  local cfg = config.get()
  local now = vim.loop.hrtime() / 1000000
  local cutoff = now - (cfg.time_window * 1000)

  -- Remove old entries from the beginning
  while #keystrokes > 0 and keystrokes[1] < cutoff do
    table.remove(keystrokes, 1)
  end
end

--- Calculate current WPM based on recent keystrokes
---@return number wpm
function M.calculate_wpm()
  M.cleanup_old_keystrokes()

  if #keystrokes < 2 then
    return 0
  end

  local cfg = config.get()
  local now = vim.loop.hrtime() / 1000000

  -- Calculate time span of recorded keystrokes
  local first_keystroke = keystrokes[1]
  local time_span_seconds = (now - first_keystroke) / 1000

  -- Avoid division by very small numbers
  if time_span_seconds < 0.5 then
    return 0
  end

  -- Standard: 5 characters = 1 word
  -- We use keystroke count as character count
  local chars_typed = #keystrokes
  local words = chars_typed / 5

  -- Calculate WPM
  -- words / (time_span_seconds / 60) = words * 60 / time_span_seconds
  local wpm = (words * 60) / time_span_seconds

  return math.floor(wpm)
end

--- Reset all tracking data
function M.reset()
  keystrokes = {}
  char_count = 0
  word_count = 0
  last_char_was_boundary = true
end

--- Get the number of keystrokes in the current window
---@return number
function M.get_keystroke_count()
  M.cleanup_old_keystrokes()
  return #keystrokes
end

return M
