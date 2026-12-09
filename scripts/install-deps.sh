#!/bin/sh
set -eu
hooks=1
for arg in "$@"; do
	case "$arg" in
	--no-hooks) hooks=0 ;;
	--noninteractive) ;;
	*)
		printf 'Unknown setup option: %s\n' "$arg" >&2
		exit 2
		;;
	esac
done
for tool in git cmake ninja clang clang++ cargo dprint python3; do
	if ! command -v "$tool" >/dev/null 2>&1; then
		printf 'Required tool not found: %s. Install it with your platform package manager.\n' "$tool" >&2
		exit 1
	fi
done
python3 scripts/bootstrap-submodules.py
cmake -P scripts/bootstrap-raplace.cmake
if [ "$hooks" = 1 ]; then sh scripts/install-git-hooks.sh; fi
cmake --version
clang --version
