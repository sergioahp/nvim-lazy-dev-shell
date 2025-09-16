{
  description = "nvim with lazy";

  # Goal: Use lazy.nvim for lazy loading and configuration, but manage
  # plugin installation/updates via Nix. Lazy should look at Nix store
  # paths for plugins rather than installing them itself.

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
          --set XDG_DATA_HOME "\$PWD/.local/share" \
          --set XDG_CONFIG_HOME "\$PWD/.local/config" \
          --set XDG_STATE_HOME "\$PWD/.local/state" \
          --set XDG_CACHE_HOME "\$PWD/.local/cache" \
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
