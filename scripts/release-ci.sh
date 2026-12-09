#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
cd "$root"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    toolchain=$(cygpath -u "$VCToolsInstallDir")
    if [ "${PROCESSOR_ARCHITECTURE:-}" = ARM64 ]; then
      linker=$(cygpath -w "$toolchain/bin/Hostarm64/arm64/link.exe")
    else
      linker=$(cygpath -w "$toolchain/bin/Hostx64/x64/link.exe")
    fi
    export CARGO_ENCODED_RUSTFLAGS="$(printf '%s\037%s' '-C' "linker=$linker")"
    ;;
esac
if command -v python3 >/dev/null 2>&1; then
	exec python3 scripts/package_release.py "$@"
fi
exec python scripts/package_release.py "$@"
