return {
  "nvim-treesitter/nvim-treesitter",
  dir = require("lazy-nix-helper").get_plugin_path("nvim-treesitter"),
  opts = {
    auto_install = false,
    ensure_installed = {},
    highlight = {
      enable = true,
    },
  },
}
