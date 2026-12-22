param(
    [switch]$SkipBuild,
    [string]$OutputDirectory = ''
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$OutputDirectory) { $OutputDirectory = Join-Path $root 'dist/V2.9.3' }
if (Test-Path -LiteralPath $OutputDirectory) { throw "Output already exists: $OutputDirectory" }
if (!$SkipBuild) {
    & (Join-Path $root 'script/release_v293/build.ps1')
    & (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 100 -V26
    & (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 50000 -V26
    & (Join-Path $root 'script/release_v293/build_coremark.ps1')
}
& python -B (Join-Path $PSScriptRoot 'package_v293.py') $root $OutputDirectory
if ($LASTEXITCODE -ne 0) { throw 'Packaging failed' }
