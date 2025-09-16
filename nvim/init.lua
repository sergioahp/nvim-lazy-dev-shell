-- Local Neovim Configuration
vim.g.mapleader = " "

-- Add local lua directories to Neovim's runtime path
local local_dir = vim.g.local_config_dir or vim.fn.getcwd() .. "/nvim"
vim.opt.rtp:prepend(local_dir)

-- Attempt to load plugins if they exist
local function safe_require(module)
  local ok, result = pcall(require, module)
  if not ok then
    vim.notify("Could not load module: " .. module, vim.log.levels.WARN)
    return nil
  end
  return result
end

-- Set up lazy.nvim (provided by nix)
local lazy = safe_require("lazy")
if lazy then
  lazy.setup({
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
