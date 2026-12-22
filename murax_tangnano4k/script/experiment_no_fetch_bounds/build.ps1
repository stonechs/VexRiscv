param([switch]$GenerateOnly)

$ErrorActionPreference = 'Stop'
$previous = $env:VEX_CHECK_FETCH_BOUNDS
try {
    $env:VEX_CHECK_FETCH_BOUNDS = '0'
    & "$PSScriptRoot/../release_v31/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'No-fetch-bounds build failed' }
} finally {
    $env:VEX_CHECK_FETCH_BOUNDS = $previous
}
