BUILD_TYPE ?= Debug
BUILD_DIR ?= build/$(BUILD_TYPE)
PREFIX ?= /usr/local
JOBS ?= 2
CMAKE_ARGS ?=
PYTHON ?= python3
C_COMPILER ?= clang
CXX_COMPILER ?= clang++
CXX_TEMPLATE_SETUP_BUILD_TYPE := $(BUILD_TYPE)
export CXX_TEMPLATE_SETUP_BUILD_TYPE
export PROJECT_NAME PROJECT_OWNER REPOSITORY_NAME PROJECT_DESCRIPTION PROJECT_VERSION SYMBOL_PREFIX LIBRARY_NAME CLI_NAME RUST_PACKAGE RUST_SYS_PACKAGE GO_MODULE GO_PACKAGE WITHOUT_RUST WITHOUT_GO DRY_RUN

.PHONY: help setup init configure build test install clean clean-deps cache-stats format format-check
help:
	@echo 'Targets: setup init configure build test install clean clean-deps cache-stats format format-check'
	@echo 'Options: BUILD_TYPE=Debug BUILD_DIR=build/Debug PREFIX=/usr/local JOBS=2 CMAKE_ARGS=...'

configure:
	cmake -S . -B "$(BUILD_DIR)" -G Ninja -DCMAKE_BUILD_TYPE="$(BUILD_TYPE)" -DCMAKE_C_COMPILER="$(C_COMPILER)" -DCMAKE_CXX_COMPILER="$(CXX_COMPILER)" $(CMAKE_ARGS)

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
ifeq ($(OS),Windows_NT)
setup:
	powershell -NoProfile -ExecutionPolicy Bypass -File scripts/install-deps.ps1
else
setup:
	sh scripts/install-deps.sh
endif

init:
	$(PYTHON) scripts/init-project.py
