param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V43
try {
    $env:VEX_RELEASE_V43 = '1'
    & "$PSScriptRoot/../release_v423/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.3 build failed' }
} finally {
    $env:VEX_RELEASE_V43 = $previous
}
