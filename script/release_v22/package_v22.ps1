param(
    [switch]$SkipBuild,
    [string]$OutputDirectory = ''
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$OutputDirectory) { $OutputDirectory = Join-Path $root 'dist/V2.2' }
if (Test-Path -LiteralPath $OutputDirectory) { throw "Output already exists: $OutputDirectory" }
if (!$SkipBuild) {
    & (Join-Path $root 'script/jtag_port/build.ps1') -V22
    & (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 100 -V22
    & (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 50000 -V22
}
& python -B (Join-Path $PSScriptRoot 'package_v22.py') $root $OutputDirectory
if ($LASTEXITCODE -ne 0) { throw 'Packaging failed' }
