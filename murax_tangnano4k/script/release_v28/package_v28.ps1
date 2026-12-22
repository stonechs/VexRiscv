param(
    [switch]$SkipBuild,
    [string]$OutputDirectory = ''
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$OutputDirectory) { $OutputDirectory = Join-Path $root 'dist/V2.8' }
if (Test-Path -LiteralPath $OutputDirectory) { throw "Output already exists: $OutputDirectory" }
if (!$SkipBuild) {
    & (Join-Path $root 'script/release_v28/build.ps1') -OriginalV28 -OutputName v28_soc
    & (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 100 -V26
    & (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 50000 -V26
    & (Join-Path $root 'script/release_v28/build_coremark.ps1')
}
& python -B (Join-Path $PSScriptRoot 'package_v28.py') $root $OutputDirectory
if ($LASTEXITCODE -ne 0) { throw 'Packaging failed' }
