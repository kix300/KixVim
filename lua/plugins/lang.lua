return {
	-- Rust : utiliser clippy pour les diagnostics à la sauvegarde
	{
		"mrcjkb/rustaceanvim",
		opts = {
			server = {
				default_settings = {
					["rust-analyzer"] = {
						check = { command = "clippy" },
					},
				},
			},
		},
	},

	-- Nix : lint avec statix
	{
		"mfussenegger/nvim-lint",
		opts = {
			linters_by_ft = {
				nix = { "statix" },
			},
		},
	},
}
