param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V441
try {
    $env:VEX_RELEASE_V441 = '1'
    & "$PSScriptRoot/../release_v44/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.4.1 build failed' }
} finally {
    $env:VEX_RELEASE_V441 = $previous
}
