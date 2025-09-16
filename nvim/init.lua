-- Local Neovim Configuration
vim.g.mapleader = " "

-- Add local lua directories to Neovim's runtime path
local local_dir = vim.g.local_config_dir or vim.fn.getcwd() .. "/nvim"
vim.opt.rtp:prepend(local_dir)

-- Load plugins from local lua/plugins directory
require("nvim-treesitter")

-- Attempt to load plugins if they exist
local function safe_require(module)
  local ok, result = pcall(require, module)
  if not ok then
    vim.notify("Could not load module: " .. module, vim.log.levels.WARN)
    return nil
  end
  return result
end

-- Try to load which-key if available
safe_require("plugins.which-key")

-- Set up lazy.nvim if available
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if vim.fn.empty(vim.fn.glob(lazypath)) ~= 1 then
  -- Lazy is already installed, configure it
  require("lazy").setup({
    spec = {
      { import = "plugins" },
    },
    performance = {
      reset_packpath = false,
      rtp = {
        reset = false,
      }
    },
  })
end