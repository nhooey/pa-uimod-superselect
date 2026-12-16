{
  description = "Super Select: a Planetary Annihilation UI mod with more ways to select units";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      flake-parts,
      systems,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import systems;

      # Partition development-only outputs (`checks`, `devShells`, `formatter`)
      # into `./dev`, keeping dev-only inputs (`devshell`, `treefmt-nix`) out of
      # the root `flake.lock` for downstream consumers.
      imports = [
        inputs.flake-parts.flakeModules.partitions
      ];

      partitionedAttrs = {
        checks = "dev";
        devShells = "dev";
        formatter = "dev";
      };

      partitions.dev = {
        extraInputsFlake = ./dev;
        module = {
          imports = [
            ./dev/flake-module.nix
          ];
        };
      };

      perSystem =
        { pkgs, ... }:
        {
          # The mod's command-line tool; its code stays in scripts/.
          packages.superselect = pkgs.writeShellApplication {
            name = "superselect";
            runtimeInputs = [ pkgs.python3 ];
            text = ''exec python3 ${./scripts/superselect.py} "$@"'';
          };
        };
    };
}
