BUILD_TYPE ?= Debug
BUILD_DIR ?= build/$(BUILD_TYPE)
PREFIX ?= /usr/local
JOBS ?= 2
CMAKE_ARGS ?=

.PHONY: help setup configure build test install clean clean-deps cache-stats format format-check
help:
	@echo 'Targets: setup configure build test install clean clean-deps cache-stats format format-check'
	@echo 'Options: BUILD_TYPE=Debug BUILD_DIR=build/Debug PREFIX=/usr/local JOBS=2 CMAKE_ARGS=...'

configure:
	cmake -S . -B "$(BUILD_DIR)" -G Ninja -DCMAKE_BUILD_TYPE="$(BUILD_TYPE)" $(CMAKE_ARGS)

build: configure
	cmake --build "$(BUILD_DIR)" --parallel "$(JOBS)"

test: build
	ctest --test-dir "$(BUILD_DIR)" --output-on-failure --parallel "$(JOBS)"

install: build
	cmake --install "$(BUILD_DIR)" --prefix "$(PREFIX)"

clean:
	cmake -E rm -rf "$(BUILD_DIR)"

clean-deps:
	cmake -E rm -rf .deps-cache

format:
	dprint fmt --incremental=false

format-check:
	dprint check --incremental=false

cache-stats:
	sccache --show-stats
setup:
	sh scripts/install-deps.sh
