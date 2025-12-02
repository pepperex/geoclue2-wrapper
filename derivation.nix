{ pkgs, ... }:
pkgs.stdenv.mkDerivation {
  name = "geoclue2-wrapper";
  src = ./src;
  nativeBuildInputs = [ (pkgs.callPackage ./python.nix { }) ];

  phases = [ "buildPhase" ];

  buildPhase = ''
    mkdir -p $out/bin
    cp $src/main.py $out/bin/geoclue2-wrapper
    patchShebangs $out/bin/geoclue2-wrapper
    chmod +x $out/bin/geoclue2-wrapper
  '';
}
