# Litoli CMake/Nix example

## Using the Nix development environment

### With flakes

```sh
nix develop
```

### Without flakes

```sh
nix-shell
```

Both give you a shell with `cmake`, `clang`, `gnumake`, `autoconf`, `automake`, `meson`, `pkg-config`, `zstd`, and the litoli SDK available at `$LITOLI_SDK`.

### Building the project

Inside the dev shell:

```sh
mkdir -p build && cd build
cmake \
  -DCMAKE_SYSROOT="$LITOLI_SDK" \
  -DCMAKE_C_COMPILER=clang \
  -DCMAKE_CXX_COMPILER=clang++ \
  -DCMAKE_C_FLAGS="-Wl,--allow-shlib-undefined" \
  -DCMAKE_EXE_LINKER_FLAGS="-Wl,--allow-shlib-undefined" \
  ..
make
```
