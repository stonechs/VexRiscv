param(
    [switch]$SkipBuild,
    [string]$OutputDirectory = ''
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$OutputDirectory) { $OutputDirectory = Join-Path $root 'dist/V2.4' }
if (Test-Path -LiteralPath $OutputDirectory) { throw "Output already exists: $OutputDirectory" }
if (!$SkipBuild) {
    & (Join-Path $root 'script/jtag_port/build.ps1') -V24
    & (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 100 -V24
    & (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 50000 -V24
}
& python -B (Join-Path $PSScriptRoot 'package_v24.py') $root $OutputDirectory
if ($LASTEXITCODE -ne 0) { throw 'Packaging failed' }
