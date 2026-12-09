param([switch]$NoHooks)
$ErrorActionPreference = 'Stop'
foreach ($tool in @('git', 'cmake', 'ninja', 'clang', 'clang++', 'cargo', 'dprint')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "Required tool not found: $tool. Install it using your platform package manager."
    }
}
git submodule update --init --recursive
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
if (-not $NoHooks) {
    & (Join-Path $PSScriptRoot '../deps/dprint-pre-commit/scripts/install.ps1') '--variant=dprint'
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
cmake --version
clang --version
