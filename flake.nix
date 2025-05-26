{
  description = "nvim with lazy";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      config = pkgs.neovimUtils.makeNeovimConfig {
        plugins = with pkgs.vimPlugins; [
          lazy-nvim
          which-key-nvim
          nvim-treesitter
        ];
        extraLuaPackages = p: [];
        extraPackages = p: [];
        luaRcContent = ''
          vim.g.mapleader = " "
          require("lazy").setup({
            spec = {
              { import = "plugins" },
            },
            root = "${pkgs.vimUtils.packDir { myNeovimPackages = { start = [ pkgs.vimPlugins.lazy-nvim ]; opt = [ ]; }; }}/pack/myNeovimPackages/start",
            performance = {
              reset_packpath = false,
              rtp = {
                reset = false,
              }
            },
            dev = {
              path = "${pkgs.vimUtils.packDir { myNeovimPackages = { start = [ pkgs.vimPlugins.lazy-nvim ]; opt = [ ]; }; }}/pack/myNeovimPackages/start",
              patterns = { "" },
            },
            install = {
              missing = false,
            },

          })
        '';
      };
      neovim-custom = pkgs.wrapNeovimUnstable
        (pkgs.neovim-unwrapped.overrideAttrs (oldAttrs: {
          buildInputs = oldAttrs.buildInputs ++ [ pkgs.tree-sitter ];
        })) config;
    in {
      devShells.x86_64-linux.default = pkgs.mkShell {
        buildInputs = [
          neovim-custom
        ];
      };

    };
}
