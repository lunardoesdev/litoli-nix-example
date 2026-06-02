{ pkgs ? import <nixpkgs> {} }:

let
  sdk = pkgs.callPackage ./. {};
in
pkgs.mkShell {
  LITOLI_SDK = "${sdk}";
  buildInputs = with pkgs; [
    cmake clang llvm lld
    gnumake ninja
    autoconf automake libtool
    meson pkg-config
    zstd git
  ];
  shellHook = ''
    export LITOLI_SDK="$LITOLI_SDK"
    export PKG_CONFIG_SYSROOT_DIR="$LITOLI_SDK"
    export PKG_CONFIG_LIBDIR="$LITOLI_SDK/usr/lib/pkgconfig:$LITOLI_SDK/usr/share/pkgconfig:$LITOLI_SDK/usr/lib/x86_64-linux-gnu/pkgconfig"
    export CC=clang
    export CXX=clang++
    export AR=llvm-ar
    export RANLIB=llvm-ranlib
    export NM=llvm-nm
    export STRIP=llvm-strip
  '';
}
