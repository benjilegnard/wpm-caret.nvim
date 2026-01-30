-- wpm-caret.nvim plugin loader
-- This file is automatically loaded by Neovim

-- Prevent loading twice
if vim.g.loaded_wpm_caret then
  return
end
vim.g.loaded_wpm_caret = true

-- Require Neovim 0.7+ for floating windows and modern API
if vim.fn.has("nvim-0.7") ~= 1 then
  vim.notify("wpm-caret.nvim requires Neovim 0.7 or higher", vim.log.levels.ERROR)
  return
end
