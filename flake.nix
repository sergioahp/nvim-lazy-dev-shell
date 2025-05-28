{
  description = "nvim with lazy";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      # Generate an init.lua via makeNeovimConfig, but do not embed it in the wrapper
      # (we will load it from project-local disk). wrapRc=false disables auto -u injection.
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
              reset_packpath = true,
              rtp = {
                reset = true,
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
      } // { wrapRc = false; };

      # Create a custom script to launch neovim with local config
      localConfigScript = pkgs.writeShellScriptBin "nvim-local" ''
        # Use local configuration without modifying XDG environment variables
        NVIM_LOCAL_DIR="$PWD/nvim"

        # Create local config directories if they don't exist
        mkdir -p "$NVIM_LOCAL_DIR"

        # Launch neovim with the custom config location
        exec ${pkgs.lib.getExe pkgs.neovim} \
          -u "$NVIM_LOCAL_DIR/init.lua" \
          --cmd "let g:local_config_dir='$NVIM_LOCAL_DIR'" \
          --cmd "set rtp+=$NVIM_LOCAL_DIR" \
          "$@"
      '';

      # Regular neovim with our config but no wrapRc
      neovim-base = pkgs.wrapNeovimUnstable
        (pkgs.neovim-unwrapped.overrideAttrs (oldAttrs: {
          buildInputs = oldAttrs.buildInputs ++ [ pkgs.tree-sitter ];
        })) config;

      # Better approach: Use makeWrapper to directly modify the wrapper
      # This allows us to have a direct -u flag without the separate script
      neovim-custom = pkgs.runCommand "neovim-with-local-config" {
        nativeBuildInputs = [ pkgs.makeWrapper ];
      } ''
        mkdir -p $out/bin
        makeWrapper ${neovim-base}/bin/nvim $out/bin/nvim \
          --add-flags "-u \$PWD/nvim/init.lua" \
          --add-flags "--cmd 'let g:local_config_dir=\"\$PWD/nvim\"'" \
          --add-flags "--cmd 'set rtp+=\$PWD/nvim'"

        # Copy everything else from the original package
        mkdir -p $out/share
        cp -r ${neovim-base}/share/* $out/share/ || true
      '';
    in {
      devShells.x86_64-linux.default = pkgs.mkShell {
        buildInputs = [ neovim-custom ];
      };

    };
}
