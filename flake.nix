{
  description = "Litoli CMake/Nix cross-compilation example";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    oldpkgs.url = "github:NixOS/nixpkgs?rev=f4b140d5b253f5e2a1ff4e5506edbf8267724bde";
  };

  outputs = { self, nixpkgs, oldpkgs, ... }: let
    systems = [ "x86_64-linux" "aarch64-linux" ];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system);
    pkgsFor = system: import nixpkgs { inherit system; };
    oldPkgsFor = system: import oldpkgs { inherit system; };

    litoli-sdk = pkgs: pkgs.stdenv.mkDerivation {
      name = "litoli-sdk";
      src = pkgs.fetchurl {
        url = "https://github.com/lunardoesdev/litoli/releases/download/0.1.0/litoli-bookworm-x86_64-unknown-linux-gnu.tar.zst";
        hash = "sha256-FGo5zReqQ57bzI7462zODDR6mRW8xBP2c/9sGUd/FIA=";
      };
      nativeBuildInputs = [ pkgs.zstd ];
      dontUnpack = true;
      dontFixup = true;
      installPhase = ''
        mkdir -p $out
        tar --zstd -xf $src -C $out
      '';
    };
  in {
    packages = forAllSystems (system: let
      pkgs = pkgsFor system;
      oldPkgs = oldPkgsFor system;
    in {
      litoli-sdk = litoli-sdk pkgs;
    });

    devShells = forAllSystems (system: let
      pkgs = pkgsFor system;
      oldPkgs = oldPkgsFor system;
      sdk = litoli-sdk pkgs;
    in {
      default = pkgs.mkShell {
        LITOLI_SDK = "${sdk}";
        buildInputs = (with pkgs; [ clang gnumake autoconf automake meson pkg-config zstd ]) ++ [oldPkgs.cmake];
        shellHook = ''
          echo "Litoli dev shell — LITOLI_SDK=$LITOLI_SDK"
        '';
      };
    });
  };
}
