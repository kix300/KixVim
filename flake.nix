{
  description = "Kix's Flake";

  inputs = {
    nixvim.url = "github:nix-community/nixvim";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixvim,
      flake-utils,
      ...
    }:
    let
      mkModule =
        install:
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          options.kixvim.enable = lib.mkEnableOption "Neovim avec la conf de Kix";

          config = lib.mkIf config.kixvim.enable (
            install self.packages.${pkgs.stdenv.hostPlatform.system}.default
          );
        };
    in
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        nvim = nixvim.legacyPackages.${system}.makeNixvimWithModule {
          inherit pkgs;
          module = import ./nixvim.nix {
            inherit pkgs;
            inherit (pkgs) lib;
          };
        };
      in
      {
        packages.default = nvim;

        apps.default = {
          type = "app";
          program = "${nvim}/bin/nvim";
        };
      }
    )
    // {
      nixosModules.default = mkModule (p: {
        environment.systemPackages = [ p ];
      });
      homeModules.default = mkModule (p: {
        home.packages = [ p ];
      });
    };
}
