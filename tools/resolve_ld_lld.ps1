param([Parameter(Mandatory)][string]$ProjectRoot)
$ErrorActionPreference = 'Stop'
$candidate = Join-Path $ProjectRoot 'tools/ld.lld.exe'
if (!(Test-Path -LiteralPath $candidate -PathType Leaf)) {
    $common = (& git -C $ProjectRoot rev-parse --git-common-dir).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Cannot locate shared project tools' }
    if (![IO.Path]::IsPathRooted($common)) { $common = Join-Path $ProjectRoot $common }
    $candidate = Join-Path (Split-Path (Resolve-Path -LiteralPath $common).Path -Parent) 'tools/ld.lld.exe'
}
if (!(Test-Path -LiteralPath $candidate -PathType Leaf)) { throw "Shared linker not found: $candidate" }
(Resolve-Path -LiteralPath $candidate).Path
