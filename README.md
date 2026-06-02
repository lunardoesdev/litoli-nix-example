# Litoli CMake/Nix example

Cross-compile a Debian-targeted project from a Nix dev shell using the
litoli Debian SDK (X11, GTK, raylib deps, …) as the sysroot and clang +
cmake + ninja from nixpkgs as the toolchain.

## Using the Nix development environment

### With flakes

```sh
nix develop
```

### Without flakes

```sh
nix-shell
```

Both give you a shell with `cmake`, `clang`/`clang++` (unwrapped, for clean
cross-compilation), `llvm-ar`/`llvm-ranlib`/`llvm-nm`/`llvm-strip`, `ninja`,
`gnumake`, `autoconf`, `automake`, `libtool`, `meson`, `pkg-config`, `zstd`,
`git`, and the litoli SDK available at `$LITOLI_SDK`. `CC` and `CXX` are
pre-pointed at the unwrapped clang from nixpkgs.

`PKG_CONFIG_SYSROOT_DIR` and `PKG_CONFIG_LIBDIR` are also set so `pkg-config`
sees only the sysroot.

## Building the project

Inside the dev shell:

```sh
mkdir -p build && cd build
cmake \
  -G Ninja \
  -DCMAKE_SYSROOT="$LITOLI_SDK" \
  -DCMAKE_C_COMPILER="$CC" \
  -DCMAKE_CXX_COMPILER="$CXX" \
  -DCMAKE_AR="$AR" \
  -DCMAKE_RANLIB="$RANLIB" \
  -DCMAKE_C_COMPILER_TARGET=x86_64-linux-gnu \
  -DCMAKE_CXX_COMPILER_TARGET=x86_64-linux-gnu \
  -DCMAKE_C_FLAGS="-Wl,--allow-shlib-undefined" \
  -DCMAKE_EXE_LINKER_FLAGS="-Wl,--allow-shlib-undefined" \
  -DCMAKE_C_COMPILER_WORKS=ON \
  -DCMAKE_CXX_COMPILER_WORKS=ON \
  -DCMAKE_FIND_ROOT_PATH="$LITOLI_SDK" \
  -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
  -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
  -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY \
  ..
ninja
```

The build uses the `litoli` SDK purely as a sysroot — every compiler, linker,
archiver, and build tool comes from nixpkgs. `raylib` is fetched and built
from source by `FetchContent` (it is not in the SDK), also using nixpkgs'
clang.

`CMakeLists.txt` also picks up `$LITOLI_SDK` automatically: it sets the
multiarch include/library paths and adds `-D_GNU_SOURCE` so glibc headers
expose `L_tmpnam` and friends.

