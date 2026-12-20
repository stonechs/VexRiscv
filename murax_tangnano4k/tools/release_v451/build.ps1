param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previousRelease = $env:VEX_RELEASE_V451
try {
    $env:VEX_RELEASE_V451 = '1'
    & "$PSScriptRoot/../release_v445/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.5.1 build failed' }
} finally {
    $env:VEX_RELEASE_V451 = $previousRelease
}
