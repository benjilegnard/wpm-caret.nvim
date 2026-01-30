-- wpm-caret.nvim - Display WPM above caret with congratulation messages
-- Main entry point

local M = {}

local config = require("wpm-caret.config")
local calculator = require("wpm-caret.calculator")
local display = require("wpm-caret.display")
local highlights = require("wpm-caret.highlights")

-- Plugin state
local enabled = false
local augroup = nil

--- Setup the plugin with user configuration
---@param user_config table|nil
function M.setup(user_config)
  -- Initialize configuration
  config.setup(user_config)

  -- Setup highlight groups
  highlights.setup()

  -- Create augroup for our autocommands
  augroup = vim.api.nvim_create_augroup("WpmCaret", { clear = true })

  -- Enable if configured
  if config.get().enabled then
    M.enable()
  end

  -- Create user commands
  vim.api.nvim_create_user_command("WpmCaretEnable", function()
    M.enable()
  end, { desc = "Enable WPM Caret" })

  vim.api.nvim_create_user_command("WpmCaretDisable", function()
    M.disable()
  end, { desc = "Disable WPM Caret" })

  vim.api.nvim_create_user_command("WpmCaretToggle", function()
    M.toggle()
  end, { desc = "Toggle WPM Caret" })

  vim.api.nvim_create_user_command("WpmCaretReset", function()
    M.reset()
  end, { desc = "Reset WPM counter" })
end

--- Enable WPM tracking
function M.enable()
  if enabled then
    return
  end

  enabled = true

  -- Clear existing autocommands
  vim.api.nvim_clear_autocmds({ group = augroup })

  -- Track keystrokes in insert mode
  vim.api.nvim_create_autocmd("InsertCharPre", {
    group = augroup,
    callback = function()
      local char = vim.v.char
      calculator.record_keystroke(char)
      -- Immediate update for responsive feel
      vim.schedule(function()
        display.update()
      end)
    end,
    desc = "Track keystrokes for WPM calculation",
  })

  -- Start update timer when entering insert mode
  vim.api.nvim_create_autocmd("InsertEnter", {
    group = augroup,
    callback = function()
      display.start_update_timer()
    end,
    desc = "Start WPM update timer",
  })

  -- Stop timer and hide when leaving insert mode
  vim.api.nvim_create_autocmd("InsertLeave", {
    group = augroup,
    callback = function()
      display.stop_update_timer()
      -- Let the hide timer handle hiding after timeout
    end,
    desc = "Stop WPM update timer",
  })

  -- Update position when cursor moves in insert mode
  vim.api.nvim_create_autocmd("CursorMovedI", {
    group = augroup,
    callback = function()
      if calculator.get_keystroke_count() > 0 then
        display.update()
      end
    end,
    desc = "Update WPM display position",
  })

  -- Cleanup on buffer leave
  vim.api.nvim_create_autocmd("BufLeave", {
    group = augroup,
    callback = function()
      display.hide()
    end,
    desc = "Hide WPM display on buffer leave",
  })

  -- Re-setup highlights on colorscheme change
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = augroup,
    callback = function()
      highlights.setup()
    end,
    desc = "Re-apply WPM highlights on colorscheme change",
  })
end

--- Disable WPM tracking
function M.disable()
  if not enabled then
    return
  end

  enabled = false

  -- Clear autocommands
  vim.api.nvim_clear_autocmds({ group = augroup })

  -- Cleanup display
  display.cleanup()

  -- Reset calculator
  calculator.reset()
end

--- Toggle WPM tracking
function M.toggle()
  if enabled then
    M.disable()
  else
    M.enable()
  end
end

--- Reset WPM counter
function M.reset()
  calculator.reset()
  display.hide()
end

--- Check if plugin is enabled
---@return boolean
function M.is_enabled()
  return enabled
end

--- Get current WPM
---@return number
function M.get_wpm()
  return calculator.calculate_wpm()
end

return M
