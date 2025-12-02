{
  description = "geoclue2-wrapper's flake";

  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      treefmt-nix,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];

      eachSystem = lib.genAttrs systems;
      eachSystemFromPkgs = f: eachSystem (system: f (import nixpkgs { inherit system; }));
    in
    {
      packages = eachSystemFromPkgs (pkgs: rec {
        default = geoclue2-wrapper;
        geoclue2-wrapper = pkgs.callPackage ./derivation.nix { };
      });

      overlays.default = final: prev: {
        geoclue2-wrapper = prev.callPackage ./derivation.nix { };
      };

      devShells = eachSystemFromPkgs (pkgs: {
        default = pkgs.mkShell {
          packages =
            with pkgs;
            [
              emacs-lsp-booster
              nil
              uv
              pyright
            ]
            ++ [ (pkgs.callPackage ./python.nix { }) ];
        };
      });

      formatter = eachSystemFromPkgs (
        pkgs: (treefmt-nix.lib.evalModule pkgs ./treefmt.nix).config.build.wrapper
      );
    };
}
