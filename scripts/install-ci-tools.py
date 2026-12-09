#!/usr/bin/env python3
"""Install hash-pinned CMake, Ninja and uv into the project cache for CI."""

import os
from pathlib import Path
import platform
import re
import subprocess
import sys
import venv

root = Path(__file__).resolve().parent.parent
system = platform.system()
if os.environ.get("CXX_TEMPLATE_DOCKER_DISTRO"):
    distro = os.environ["CXX_TEMPLATE_DOCKER_DISTRO"].lower()
    if not re.fullmatch(r"[a-z0-9_-]+", distro):
        raise SystemExit("invalid Docker distribution identifier")
    cache_platform = Path("Docker") / distro
elif system == "Windows":
    cache_platform = Path("Windows")
elif system == "Darwin":
    cache_platform = Path("macOS")
elif Path("/.dockerenv").is_file():
    release = Path("/etc/os-release")
    match = (
        re.search(
            r'^ID=["\']?([A-Za-z0-9_-]+)',
            release.read_text(encoding="utf-8"),
            re.MULTILINE,
        )
        if release.is_file()
        else None
    )
    cache_platform = Path("Docker") / (match.group(1).lower() if match else "unknown")
elif os.environ.get("WSL_DISTRO_NAME"):
    distro = re.sub(r"[^a-z0-9_-]", "-", os.environ["WSL_DISTRO_NAME"].lower())
    distro = (
        "ubuntu"
        if distro.startswith("ubuntu")
        else "arch"
        if distro.startswith("arch")
        else distro
    )
    cache_platform = Path("WSL") / distro
else:
    cache_platform = Path("Linux")
build_type = os.environ.get("CXX_TEMPLATE_SETUP_BUILD_TYPE", "Release")
if build_type not in {"Debug", "Release", "RelWithDebInfo", "MinSizeRel"}:
    raise SystemExit(f"unsupported build type: {build_type}")
base = root / ".deps-cache" / build_type / cache_platform
environment = base / "build" / "ci-tools"
bin_dir = environment / ("Scripts" if os.name == "nt" else "bin")
python = bin_dir / ("python.exe" if os.name == "nt" else "python")
if not python.is_file():
    venv.EnvBuilder(with_pip=True).create(environment)
env = os.environ.copy()
env["PIP_CACHE_DIR"] = str(base / "src" / "pip")
env["PIP_DISABLE_PIP_VERSION_CHECK"] = "1"
subprocess.run(
    [
        str(python),
        "-m",
        "pip",
        "install",
        "--only-binary=:all:",
        "--require-hashes",
        "-r",
        str(root / "scripts/ci-tools-requirements.txt"),
    ],
    env=env,
    check=True,
    stdout=sys.stderr,
)
if os.environ.get("GITHUB_PATH"):
    with open(os.environ["GITHUB_PATH"], "a", encoding="utf-8") as github_path:
        github_path.write(str(bin_dir) + "\n")
print(bin_dir)
