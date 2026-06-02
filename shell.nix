{ pkgs ? import <nixpkgs> {} }:

let
  sdk = pkgs.callPackage ./. {};
  clang' = pkgs.llvmPackages.clang-unwrapped;
  binutils' = pkgs.llvmPackages.bintools-unwrapped;
in
pkgs.mkShell {
  LITOLI_SDK = "${sdk}";
  buildInputs = with pkgs; [
    cmake
    clang'
    binutils'
    gnumake
    ninja
    autoconf
    automake
    libtool
    meson
    pkg-config
    zstd
    git
  ];
  shellHook = ''
    export LITOLI_SDK="$LITOLI_SDK"
    export PKG_CONFIG_SYSROOT_DIR="$LITOLI_SDK"
    export PKG_CONFIG_LIBDIR="$LITOLI_SDK/usr/lib/pkgconfig:$LITOLI_SDK/usr/share/pkgconfig:$LITOLI_SDK/usr/lib/x86_64-linux-gnu/pkgconfig"
    export CC=${clang'}/bin/clang
    export CXX=${clang'}/bin/clang++
    export AR=${binutils'}/bin/llvm-ar
    export RANLIB=${binutils'}/bin/llvm-ranlib
    export NM=${binutils'}/bin/llvm-nm
    export STRIP=${binutils'}/bin/llvm-strip
  '';
}
