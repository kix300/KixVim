{ pkgs, lib, ... }:
let
  lazyPath = pkgs.linkFarm "lazy-plugins" (
    map
      (drv: {
        name = lib.getName drv;
        path = drv;
      })
      (
        with pkgs.vimPlugins;
        [
          LazyVim
          telescope-fzf-native-nvim
        ]
      )
  );
in
{
  vimAlias = true;
  viAlias = true;

  opts.clipboard = "unnamedplus";

  extraPlugins = [ pkgs.vimPlugins.lazy-nvim ];

  plugins = {
    none-ls = {
      enable = true;
      sources.formatting.nixfmt.enable = true;
    };
    lsp = {
      enable = true;
      servers = {
        pyright.enable = true;
        statix.enable = true;
        ts_ls.enable = true;
      };
    };
  };

  extraPackages = with pkgs; [
    lua-language-server
    stylua
    tree-sitter
    gcc
    git
    ripgrep
    fd
    wl-clipboard
    fzf
    statix
    nixfmt
  ];

  extraConfigLua = ''
    require("lazy").setup({
        defaults = { lazy = true },
        performance = {
        reset_packpath = false,
        rtp = { reset = false },
        },
        dev = {
        path = "${lazyPath}",
        patterns = { "" },
        fallback = true,
        },
        spec = {
        { "LazyVim/LazyVim", import = "lazyvim.plugins" },
        { "RRethy/base16-nvim", lazy = false, priority = 1000 },
        { "nvim-telescope/telescope-fzf-native.nvim", enabled = true },
        { "mason-org/mason-lspconfig.nvim", enabled = false },
        { "mason-org/mason.nvim", enabled = false },
        { import = "plugins" },
        },
        })
  '';

  extraFiles."lua".source = ./lua;
}
