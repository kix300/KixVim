{ pkgs, lib, ... }:
let
  lazyPath = pkgs.linkFarm "lazy-plugins" (map
    (drv: { name = lib.getName drv; path = drv; })
    (with pkgs.vimPlugins; [
      LazyVim
      telescope-fzf-native-nvim
    ]));
in
{
	# enable = true;
	vimAlias = true;
	viAlias = true;

	opts = {
		clipboard = "unnamedplus";
	};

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
			ripgrep
			wl-clipboard
			fzf
			statix
			nixfmt
	];

	extraConfigLua =
		let
		plugins = with pkgs.vimPlugins; [
		LazyVim
		];
	mkEntryFromDrv = drv:
		if lib.isDerivation drv then
		{ name = "${lib.getName drv}"; path = drv; }
		else drv;
	lazyPath = pkgs.linkFarm "lazy-plugins" (builtins.map mkEntryFromDrv plugins);
	in
		''
		require("lazy").setup({
				defaults = { lazy = true },
				dev = {
				path = "${lazyPath}/pack/myNeovimPackages/start",
				patterns = { "" },
				fallback = true,
				},
				spec = {
				{ "LazyVim/LazyVim", import = "lazyvim.plugins" },
				{ "RRethy/base16-nvim", lazy = false, priority = 1000 },
				{ "nvim-telescope/telescope-fzf-native.nvim", enabled = true },
				{ "mason-org/mason-lspconfig.nvim", enabled = false },
				{ "mason-org/mason.nvim", enabled = false },
				{ "lazyvim.plugins.extras.editor.snacks_picker", enabled = false },
				{ "lazyvim.plugins.lsp.keymaps", enabled = false },
				{ import = "plugins" },
				{ "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = {} } },
				},
				})
	vim.g.clipboard = {
		name = "wl-clipboard (Wayland)",
		copy = {
			["+"] = "${pkgs.wl-clipboard}/bin/wl-copy --foreground --type text/plain",
			["*"] = "${pkgs.wl-clipboard}/bin/wl-copy --foreground --primary --type text/plain",
		},
		paste = {
			["+"] = "${pkgs.wl-clipboard}/bin/wl-paste --no-newline",
			["*"] = "${pkgs.wl-clipboard}/bin/wl-paste --no-newline --primary",
		},
		cache_enabled = true,
	}
	'';

	extraFiles."lua".source = ./lua;
}
