FROM docker.io/library/ubuntu:22.04@sha256:b000e69a50ff940390233025e7a337fb8469b509e2334fa4d018ac30f3e18cdb

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    binutils ca-certificates g++-12 gcc-12 git make ninja-build pkg-config python3-pip time \
    && printf '%s\n' 'cmake==3.30.3 --hash=sha256:6e294e3f424175b085809f713dd7ee36edd36b6b8a579911ef90359d8f884658 --hash=sha256:30c2cdf8a863573a5fd7bf39159fbb96e75ac1955e481d35e5295ac601ea23af' \
        | python3 -m pip install --no-cache-dir --only-binary=:all: --require-hashes -r /dev/stdin \
    && rm -rf /var/lib/apt/lists/*
