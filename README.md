# litoli × CMake × Nix cross-compilation demo

Cross-compile a tiny raylib project for Debian **x86_64-linux-gnu** from any
host that has `clang`/`lld`/`cmake`/`ninja` available. The [litoli](https://github.com/lunardoesdev/litoli)
Debian sysroot (X11, GTK, raylib deps, …) is used purely as a *sysroot* — every
compiler, linker, archiver and build tool comes from your host.

`CMakeLists.txt` is a normal, vanilla raylib project with no cross-compile
hacks baked in. The cross-compile configuration lives entirely in the `cmake`
command line (or, equivalently, a toolchain file you pass to cmake).

## 1. Get a toolchain

The dev shell from `flake.nix` / `shell.nix` provides unwrapped
`clang`/`clang++` and `lld` from nixpkgs, plus `cmake`, `ninja`, `pkg-config`,
`meson`, autotools and `git`. It also exports `$LITOLI_SDK` pointing at the
sysroot.

### With flakes

```sh
nix develop
```

### Without flakes

```sh
nix-shell
```

You can also use any host where `clang`, `clang++` and `lld` are on `PATH` —
just point `$LITOLI_SDK` at the extracted sysroot:

```sh
export LITOLI_SDK=$HOME/litoli
```

## 2. Configure & build

```sh
mkdir -p build && cd build

cmake -G Ninja .. \
  -DCMAKE_C_COMPILER="$CC" \
  -DCMAKE_CXX_COMPILER="$CXX" \
  -DCMAKE_AR="$AR" \
  -DCMAKE_RANLIB="$RANLIB" \
  -DCMAKE_SYSROOT="$LITOLI_SDK" \
  -DCMAKE_C_COMPILER_TARGET=x86_64-linux-gnu \
  -DCMAKE_CXX_COMPILER_TARGET=x86_64-linux-gnu \
  -DCMAKE_C_FLAGS="-D_GNU_SOURCE" \
  -DCMAKE_CXX_FLAGS="-D_GNU_SOURCE" \
  -DCMAKE_EXE_LINKER_FLAGS="-fuse-ld=lld -Wl,--allow-shlib-undefined -Wl,--dynamic-linker=/lib64/ld-linux-x86-64.so.2" \
  -DCMAKE_SHARED_LINKER_FLAGS="-fuse-ld=lld -Wl,--allow-shlib-undefined" \
  -DCMAKE_C_COMPILER_WORKS=ON \
  -DCMAKE_CXX_COMPILER_WORKS=ON \
  -DCMAKE_FIND_ROOT_PATH="$LITOLI_SDK" \
  -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
  -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
  -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY \
  -DCMAKE_LIBRARY_PATH="$LITOLI_SDK/usr/lib/x86_64-linux-gnu" \
  -DCMAKE_INCLUDE_PATH="$LITOLI_SDK/usr/include"

ninja
./MyRaylibProject
```

### What each flag does

| Flag | Why |
| --- | --- |
| `-DCMAKE_C_COMPILER="$CC"` etc. | Use nixpkgs' unwrapped `clang` / `lld` / `llvm-ar` etc. instead of any host wrappers |
| `-DCMAKE_SYSROOT=…` | Point cmake at the litoli sysroot |
| `-DCMAKE_C_COMPILER_TARGET=x86_64-linux-gnu` | Tell clang to emit code for Debian's target triple |
| `-DCMAKE_C_FLAGS=-D_GNU_SOURCE` | Make glibc expose POSIX symbols (e.g. `L_tmpnam`) |
| `-DCMAKE_EXE_LINKER_FLAGS=-fuse-ld=lld` | Use LLVM `lld` (unwrapped, from nixpkgs), not the host's `bfd` |
| `-Wl,--allow-shlib-undefined` | The SDK's `libc.so.6` references symbols resolved at runtime by the dynamic linker; without this, `lld` aborts |
| `-Wl,--dynamic-linker=/lib64/ld-linux-x86-64.so.2` | Pin the ELF interpreter to the Debian loader (clang's default for this target is the wrong path) |
| `-DCMAKE_C_COMPILER_WORKS=ON` | Skip cmake's compiler test program (it can't link a native test binary in a cross setup) |
| `-DCMAKE_FIND_ROOT_PATH=…` + `*_MODE_…=ONLY` | Forbid cmake from picking up host libs/headers/pkg-config |
| `-DCMAKE_LIBRARY_PATH=…/usr/lib/x86_64-linux-gnu` | The sysroot uses Debian's multiarch layout; point cmake's find modules at the right lib dir |
| `-DCMAKE_INCLUDE_PATH=…/usr/include` | Same for headers |

## 3. Resulting binary

The `ninja` step produces a `build/MyRaylibProject` that is a regular Debian
x86-64 ELF linked against the SDK's libs:

```
$ file build/MyRaylibProject
ELF 64-bit LSB pie executable, x86-64, … dynamically linked …
$ readelf -p .interp build/MyRaylibProject
  /lib64/ld-linux-x86-64.so.2
$ ldd build/MyRaylibProject | head
  libOpenGL.so.0 => /lib/x86_64-linux-gnu/libOpenGL.so.0
  libX11.so.6   => /lib/x86_64-linux-gnu/libX11.so.6
  …
```

It runs natively on any Debian/Ubuntu x86-64 system — including the host you
built it on, if that host is Debian-based.

## 4. Reproducing outside Nix

Nothing in this project is Nix-specific apart from the sysroot tarball and the
dev shell. On any host with `clang`, `lld`, `cmake`, `ninja` installed:

```sh
tar --zstd -xf litoli-bookworm-x86_64-unknown-linux-gnu.tar.zst -C $HOME/litoli
export LITOLI_SDK=$HOME/litoli
export CC=clang CXX=clang++ AR=llvm-ar RANLIB=llvm-ranlib
# …then run the cmake invocation from §2 unchanged.
```
