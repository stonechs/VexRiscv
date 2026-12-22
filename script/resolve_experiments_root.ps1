param([Parameter(Mandatory)][string]$ProjectRoot)
$ErrorActionPreference = 'Stop'
$common = (& git -C $ProjectRoot rev-parse --git-common-dir).Trim()
if ($LASTEXITCODE -ne 0) { throw 'Cannot locate project repository' }
if (![IO.Path]::IsPathRooted($common)) { $common = Join-Path $ProjectRoot $common }
$main = Split-Path (Resolve-Path -LiteralPath $common).Path -Parent
Join-Path (Split-Path $main -Parent) 'experiments'
