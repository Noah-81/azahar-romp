#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

case ${1:-} in
    --prepare)
        mkdir -p .build
        revision=b354888d38e94d3d0df487ffa8be5759b1741ff4
        if [[ ! -d .build/source/.git ]]; then
            git clone --depth 1 --branch 2127.1 https://github.com/azahar-emu/azahar.git .build/source
        fi
        [[ $(git -C .build/source rev-parse HEAD) == "$revision" ]]
        git -C .build/source submodule update --init --recursive --depth 1 --jobs 4
        for patch in "$PWD"/00{1,2}-*.patch; do
            if git -C .build/source apply --check "$patch" 2>/dev/null; then
                git -C .build/source apply "$patch"
            else
                git -C .build/source apply --reverse --check "$patch"
            fi
        done
        git -C .build/source diff --check
        ;;
    --linux)
        export CC=gcc-12 CXX=g++-12
        cmake -S .build/source -B .build/linux -G Ninja -DCMAKE_BUILD_TYPE=Release \
            -DENABLE_LIBRETRO=ON -DENABLE_LTO=OFF -DENABLE_TESTS=OFF
        time cmake --build .build/linux --target citra_libretro --parallel "${JOBS:-4}"
        strip --strip-unneeded -o .build/azahar_libretro.so .build/linux/bin/Release/azahar_libretro.so
        ;;
    '')
        ./build.sh --prepare
        image=localhost/azahar-romp-build:jammy
        memory=${BUILD_MEMORY:-4g}
        mkdir -p .build/image-context
        podman build --platform linux/amd64 --tag "$image" --file Containerfile .build/image-context
        podman run --rm --network none --userns=keep-id --memory "$memory" --memory-swap "$memory" \
            --env "JOBS=${JOBS:-4}" --volume "$PWD:/work" "$image" /work/build.sh --linux
        ;;
    *)
        echo "Usage: $0 [--prepare | --linux]" >&2
        exit 2
        ;;
esac
