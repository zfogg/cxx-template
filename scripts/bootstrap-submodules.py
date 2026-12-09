#!/usr/bin/env python3
"""Restore pinned submodule gitlinks omitted by GitHub template generation.

GitHub may copy .gitmodules while omitting gitlinks. Restored gitlinks are
intentionally staged so they can be committed in the generated repository.
Existing checkouts and differently pinned gitlinks are never overwritten.
"""

import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
PINS = {
    "deps/cmake-utils": "8b395af3979a49fa1ae86c68cf507d17515c115f",
    "deps/raplace": "276235a8ae72070a5c273c96531701fba989565d",
    "deps/dprint-pre-commit": "e1bf6eab93fd8dbf4fdd70d2950861de96da67ea",
}


def git(*args: str) -> subprocess.CompletedProcess:
    return subprocess.run(
        ["git", "-C", str(ROOT), *args], check=True, capture_output=True, text=True
    )


def main() -> int:
    missing = []
    for path, pin in PINS.items():
        entry = git("ls-files", "--stage", "--", path).stdout.strip()
        if entry:
            fields = entry.split(None, 3)
            if (
                len(fields) != 4
                or fields[0] != "160000"
                or fields[1] != pin
                or fields[2] != "0"
            ):
                raise RuntimeError(
                    f"{path} is already tracked differently; refusing to replace it"
                )
            continue
        destination = ROOT / path
        if destination.is_symlink() or (
            destination.exists()
            and (not destination.is_dir() or any(destination.iterdir()))
        ):
            raise RuntimeError(
                f"{path} exists and is not an empty directory; refusing to replace it"
            )
        missing.append((path, pin))

    for path, pin in missing:
        git("update-index", "--add", "--cacheinfo", f"160000,{pin},{path}")
        print(f"Restored and staged {path} at {pin}", flush=True)
    subprocess.run(
        ["git", "-C", str(ROOT), "submodule", "update", "--init", "--recursive"],
        check=True,
    )
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (RuntimeError, subprocess.CalledProcessError) as exc:
        print(f"submodule bootstrap: {exc}", file=sys.stderr)
        sys.exit(1)
