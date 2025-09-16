-- Local Neovim Configuration
vim.g.mapleader = " "

-- Add local lua directories to Neovim's runtime path
local local_dir = vim.g.local_config_dir or vim.fn.getcwd() .. "/nvim"
vim.opt.rtp:prepend(local_dir)

-- Plugin table will be injected by Nix flake
-- This is a fallback for non-Nix systems
local plugins = {}

-- Lazy-nix-helper path will be injected by Nix flake
local lazy_nix_helper_path = nil

-- Bootstrap lazy-nix-helper on non-Nix systems
if not lazy_nix_helper_path or not vim.loop.fs_stat(lazy_nix_helper_path) then
  lazy_nix_helper_path = vim.fn.stdpath("data") .. "/lazy_nix_helper/lazy-nix-helper.nvim"
  if not vim.loop.fs_stat(lazy_nix_helper_path) then
    vim.fn.system({
      "git",
      "clone",
      "--filter=blob:none",
      "https://github.com/b-src/lazy-nix-helper.nvim.git",
      lazy_nix_helper_path,
    })
  end
end

-- Add lazy-nix-helper to runtime path
vim.opt.rtp:prepend(lazy_nix_helper_path)

-- Set up lazy-nix-helper
local non_nix_lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
require("lazy-nix-helper").setup({
  lazypath = non_nix_lazypath,
  input_plugin_table = plugins
})

-- Get lazypath from lazy-nix-helper
local lazypath = require("lazy-nix-helper").lazypath()

-- Bootstrap lazy.nvim on non-Nix systems
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end

-- Add lazy.nvim to runtime path
vim.opt.rtp:prepend(lazypath)

-- Set up lazy.nvim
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
