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

  extraPackages = with pkgs; [
    tree-sitter
    gcc
    git
    ripgrep
    fd
    wl-clipboard
    fzf
	
    # Lua / shell
    lua-language-server
    stylua
    shfmt

    # Nix
    nil
    nixfmt
    statix

    # Python
    pyright
    ruff

    # TypeScript / JavaScript
    vtsls
    prettier

    # TOML
    taplo

    # Rust
    cargo
    rustc
    rustfmt
    clippy
    rust-analyzer
    lldb # débogueur (lldb-dap)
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
        -- L'ordre compte : LazyVim, puis les extras, puis tes plugins
        { "LazyVim/LazyVim", import = "lazyvim.plugins" },
        { import = "lazyvim.plugins.extras.lang.rust" },
        { import = "lazyvim.plugins.extras.lang.nix" },
        { import = "lazyvim.plugins.extras.lang.python" },
        { import = "lazyvim.plugins.extras.lang.typescript" },
        { import = "lazyvim.plugins.extras.lang.toml" },
        { import = "lazyvim.plugins.extras.formatting.prettier" },
        { import = "lazyvim.plugins.extras.dap.core" },

        { "RRethy/base16-nvim", lazy = false, priority = 1000 },
        { "nvim-telescope/telescope-fzf-native.nvim", enabled = true },

        -- Mason désactivé : tout vient de Nix
        { "mason-org/mason-lspconfig.nvim", enabled = false },
        { "mason-org/mason.nvim", enabled = false },
        { "jay-babu/mason-nvim-dap.nvim", enabled = false },

        { import = "plugins" },
      },
    })
  '';

  extraFiles."lua".source = ./lua;
}
