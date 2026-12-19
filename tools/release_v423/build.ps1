param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V423
try {
    $env:VEX_RELEASE_V423 = '1'
    & "$PSScriptRoot/../release_v422/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.2.3 build failed' }
} finally {
    $env:VEX_RELEASE_V423 = $previous
}
