#!/usr/bin/env bash
# Cloud Agent install: prepare the toolchain, build DuckDB (reldebug), and set
# up the formatting tools. Must stay idempotent: it may run repeatedly and
# against cached state.
set -euo pipefail

cd "$(dirname "$0")/.."

# System build dependencies for DuckDB (C++17, CMake, Ninja) plus the OpenSSL
# and libcurl headers used by extensions such as httpfs.
# - libstdc++-14-dev: the default clang selects the GCC 14 toolchain, so without
#   it linking fails with "cannot find -lstdc++".
# - python3-venv: required to build the formatting virtualenv (make format_venv).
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
	git \
	python3 \
	python3-venv \
	python3-pip

# typos-cli is invoked by scripts/format.py but is not packaged for apt.
# Install the pinned static binary so `make format-fix` / `make format-check`
# succeed instead of exiting non-zero.
TYPOS_VERSION=1.49.0
if [ "$(typos --version 2>/dev/null | awk '{print $2}')" != "$TYPOS_VERSION" ]; then
	typos_tmp="$(mktemp -d)"
	curl -fsSL "https://github.com/crate-ci/typos/releases/download/v${TYPOS_VERSION}/typos-v${TYPOS_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
		| tar -xz -C "$typos_tmp"
	sudo install -m755 "$typos_tmp/typos" /usr/local/bin/typos
	rm -rf "$typos_tmp"
fi

# Build the optimized-with-assertions binary recommended for development.
# Incremental and ccache-accelerated on repeat runs.
export CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-$(nproc)}"
make reldebug

# Pre-create the formatting virtualenv (black, clang-format, cmake-format) so
# `make format-fix` works out of the box. Idempotent: skipped if already built.
make format_venv
