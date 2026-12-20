param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V443
try {
    $env:VEX_RELEASE_V443 = '1'
    & "$PSScriptRoot/../release_v442/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.4.3 build failed' }
} finally { $env:VEX_RELEASE_V443 = $previous }
