param([switch]$NoHooks)
$ErrorActionPreference = 'Stop'
foreach ($tool in @('git', 'cmake', 'ninja', 'clang', 'clang++', 'cargo', 'dprint', 'python')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "Required tool not found: $tool. Install it using your platform package manager."
    }
}
python (Join-Path $PSScriptRoot 'bootstrap-submodules.py')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
cmake -P (Join-Path $PSScriptRoot 'bootstrap-raplace.cmake')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
if (-not $NoHooks) {
    & (Join-Path $PSScriptRoot '../deps/dprint-pre-commit/scripts/install.ps1') '--variant=dprint'
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
cmake --version
clang --version
