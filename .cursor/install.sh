#!/usr/bin/env bash
# Cloud Agent install: install Linux build deps and compile DuckDB (reldebug).
# Must stay idempotent: it may run repeatedly and against cached state.
set -euo pipefail

cd "$(dirname "$0")/.."

# Official Ubuntu/Debian CLI deps plus Clang 18's GCC 14 libstdc++ and ccache.
# /usr/bin/c++ is Clang 18 and selects the GCC 14 toolchain; without
# libstdc++-14-dev, CMake's compiler test fails with "cannot find -lstdc++".
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends \
	build-essential \
	cmake \
	ninja-build \
	ccache \
	libstdc++-14-dev \
	libssl-dev \
	libcurl4-openssl-dev \
	python3 \
	python3-venv \
	git

# Optimized-with-debug-symbols binary recommended for development.
# Incremental and ccache-accelerated on repeat runs.
export CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}"
make reldebug

# clang-format 11.0.1, black, and cmake-format for `make format-fix`.
make format_venv
