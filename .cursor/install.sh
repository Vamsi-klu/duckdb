#!/usr/bin/env bash
# Cloud Agent install: prepare toolchain and build DuckDB (reldebug).
# Must stay idempotent: it may run repeatedly and against cached state.
set -euo pipefail

cd "$(dirname "$0")/.."

# System build dependencies for DuckDB (C++17, CMake, Ninja).
# apt-get install is a no-op when the packages are already present.
# libstdc++-14-dev is required because the default clang selects the GCC 14
# toolchain; without it linking fails with "cannot find -lstdc++".
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends \
	build-essential \
	cmake \
	ninja-build \
	ccache \
	libstdc++-14-dev \
	git \
	python3

# Build the optimized-with-assertions binary recommended for development.
# Incremental and ccache-accelerated on repeat runs.
export CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}"
make reldebug
