param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V444
try {
    $env:VEX_RELEASE_V444 = '1'
    & "$PSScriptRoot/../release_v443/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.4.4 build failed' }
} finally { $env:VEX_RELEASE_V444 = $previous }
