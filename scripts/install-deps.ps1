param([switch]$NoHooks, [switch]$WithGo)
$ErrorActionPreference = 'Stop'
$isCi = $env:CI -eq 'true'
if ($isCi) {
    $NoHooks = $true
    if (-not $env:CXX_TEMPLATE_SETUP_BUILD_TYPE) { $env:CXX_TEMPLATE_SETUP_BUILD_TYPE = 'Release' }
    $needsTools = -not (Get-Command cmake -ErrorAction SilentlyContinue) -or -not (Get-Command ninja -ErrorAction SilentlyContinue) -or -not (Get-Command uv -ErrorAction SilentlyContinue)
    if (-not $needsTools) {
        $version = (cmake --version | Select-Object -First 1) -replace '^cmake version ', ''
        $needsTools = [version]$version -lt [version]'4.5'
    }
    if ($needsTools) {
        $ciBin = python (Join-Path $PSScriptRoot 'install-ci-tools.py')
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        $env:PATH = "$ciBin;$env:PATH"
    }
}
$required = @('git', 'cmake', 'ninja', 'clang', 'clang++', 'python')
if (-not $env:RAPLACE_EXECUTABLE) { $required += 'cargo' }
if ($WithGo) { $required += @('go', 'pkg-config') }
if (-not $isCi) { $required += 'dprint' }
foreach ($tool in $required) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "Required tool not found: $tool. Install it using your platform package manager."
    }
}
git submodule init
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
git submodule update --recursive
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
cmake -P (Join-Path $PSScriptRoot 'bootstrap-raplace.cmake')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
if (-not $NoHooks) {
    & (Join-Path $PSScriptRoot '../deps/dprint-pre-commit/scripts/install.ps1') '--variant=dprint'
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
cmake --version
clang --version
