# Azahar for RomP

This repository builds the Linux and Windows x86_64 libretro core for RomP from
[Azahar 2127.1 (b354888)](https://github.com/azahar-emu/azahar/tree/b354888d38e94d3d0df487ffa8be5759b1741ff4).
The [upstream Azahar repository](https://github.com/azahar-emu/azahar) provides the
original source and pins the recursive submodules used by the build.

- `001-romp-read-only.patch` adds read-only guest memory access via
  `romp_read_memory` and `romp_title_id`, adapted from the
  [Souldew memory patch](https://github.com/souldewapp/souldew/blob/main/native/azahar-patch/souldew-memory.patch)
  (GPL-3.0). Call both on the emulation thread between `retro_run` calls.
- `002-amd-vulkan-2745.patch` applies the AMD Vulkan image creation workaround
  from [Azahar PR #2745](https://github.com/azahar-emu/azahar/pull/2745).

## Build

On Linux x86_64 with Git and rootless Podman, run `./build.sh`. It fetches the
pinned source and submodules, applies both patches and builds
`.build/azahar_libretro.so` in Ubuntu 22.04. Set `JOBS` or `BUILD_MEMORY` to
adjust parallelism or the container memory limit.

To cross-build the Windows DLL on Linux x86_64 with Git and Docker, run
`./build.sh --prepare`, then use the MXE/MinGW 12 container and build commands
in the [release workflow](.github/workflows/release.yml), based on
[Azahar's 2127.1 libretro CI](https://github.com/azahar-emu/azahar/blob/2127.1/.github/workflows/libretro.yml).

Tagged [releases](https://github.com/Noah-81/azahar-romp/releases) include the
two core ZIPs and `SHA256SUMS`. Run `sha256sum -c SHA256SUMS` in the download
directory before extracting the cores. The source and build instructions
corresponding to a release are identified by its tag.

Licensed under the [GNU GPL version 3](LICENSE).
