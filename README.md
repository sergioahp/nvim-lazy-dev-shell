# Neovim with Nix and lazy.nvim

A reproducible Neovim setup that uses Nix for plugin installation/updates and lazy.nvim for configuration and lazy loading.

**Note**: This is my personal development environment with my developer tooling and configuration preferences.

## Features

- **Nix-managed plugins**: All plugins installed via Nix for reproducibility
- **lazy.nvim configuration**: Plugin configuration and lazy loading handled by lazy.nvim
- **Complete isolation**: Uses local `.local/` directory instead of `~/.config/nvim`
- **Treesitter integration**: Grammars installed via Nix, no runtime compilation needed
- **lazy-nix-helper**: Bridges Nix plugin management with lazy.nvim configuration

## Usage

Enter the development shell to use the configured Neovim:

```bash
nix develop
nvim
```

## Architecture

- **Nix side**: Plugin installation, treesitter grammars, system dependencies
- **Neovim side**: Plugin configuration in `nvim/lua/plugins/`
- **Bridge**: lazy-nix-helper maps Nix store paths to lazy.nvim

## Directory Structure

```
nvim/
├── init.lua                    # Main neovim config with lazy-nix-helper setup
└── lua/
    └── plugins/
        ├── nvim-treesitter.lua # Treesitter configuration
        └── which-key.lua      # Which-key configuration
.local/                         # Isolated neovim data (gitignored)
├── share/nvim/                # Plugin data
├── state/nvim/                # Plugin state
└── cache/nvim/                # Plugin cache
flake.nix                      # Nix configuration with plugin definitions
```

## Adding Plugins

1. Add plugin to `flake.nix` in the `plugins` list
2. Create configuration file in `nvim/lua/plugins/`
3. Use `require("lazy-nix-helper").get_plugin_path("plugin-name")` for the `dir` field

## Goal

> Use lazy.nvim for lazy loading and configuration, but manage plugin installation/updates via Nix.

This setup provides the best of both worlds: Nix's reproducibility for installation and lazy.nvim's sophisticated configuration system.