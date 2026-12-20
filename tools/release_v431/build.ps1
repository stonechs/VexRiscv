param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V431
try {
    $env:VEX_RELEASE_V431 = '1'
    & "$PSScriptRoot/../release_v43/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.3.1 build failed' }
} finally {
    $env:VEX_RELEASE_V431 = $previous
}
