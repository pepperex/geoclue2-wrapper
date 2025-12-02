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

      mkPythonDependencies =
        pythonPkgs: with pythonPkgs; [
          sdbus
        ];

      mkPython = pkgs: pkgs.python3.withPackages mkPythonDependencies;
    in
    {
      packages = eachSystemFromPkgs (pkgs: rec {
        default = geoclue2-wrapper;
        geoclue2-wrapper = pkgs.stdenv.mkDerivation {
          name = "geoclue2-wrapper";
          src = ./main.py;
          nativeBuildInputs = [ (mkPython pkgs) ];

          phases = [ "buildPhase" ];

          buildPhase = ''
            mkdir -p $out/bin
            cp $src $out/bin/geoclue2-wrapper
            patchShebangs $out/bin/geoclue2-wrapper
            chmod +x $out/bin/geoclue2-wrapper
          '';
        };
      });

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
            ++ [ (mkPython pkgs) ];
        };
      });

      formatter = eachSystemFromPkgs (
        pkgs: (treefmt-nix.lib.evalModule pkgs ./treefmt.nix).config.build.wrapper
      );
    };
}
