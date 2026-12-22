param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V442
try {
    $env:VEX_RELEASE_V442 = '1'
    & "$PSScriptRoot/../release_v441/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.4.2 build failed' }
} finally {
    $env:VEX_RELEASE_V442 = $previous
}
