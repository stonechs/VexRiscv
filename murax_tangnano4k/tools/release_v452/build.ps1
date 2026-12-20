param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previousRelease = $env:VEX_RELEASE_V452
$previousSplit = $env:VEX_MUL_SPLIT_WRITEBACK
try {
    $env:VEX_RELEASE_V452 = '1'
    $env:VEX_MUL_SPLIT_WRITEBACK = '1'
    & "$PSScriptRoot/../release_v451/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.5.2 build failed' }
} finally {
    $env:VEX_RELEASE_V452 = $previousRelease
    $env:VEX_MUL_SPLIT_WRITEBACK = $previousSplit
}
