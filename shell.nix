{ pkgs ? import <nixpkgs> {} }:

let
  sdk = pkgs.callPackage ./. {};
in
pkgs.mkShell {
  LITOLI_SDK = "${sdk}";
  buildInputs = with pkgs; [ cmake clang gnumake autoconf automake meson pkg-config zstd ];
}
