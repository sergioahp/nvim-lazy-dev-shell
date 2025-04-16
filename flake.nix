{
  description = "nvim with image.nvim";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      config = pkgs.neovimUtils.makeNeovimConfig {
        plugins = [ pkgs.vimPlugins.image-nvim ];
        extraLuaPackages = p: [ p.magick ];
        extraPackages = p: [ p.imagemagick p.ueberzug ];
        customRC = ''
          lua << EOF
          require("image").setup({backend="ueberzug"})
          EOF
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
          pkgs.ueberzugpp
        ];
      };

    };
}
