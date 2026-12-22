param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$root=(Resolve-Path "$PSScriptRoot/../..").Path
$previous=$env:VEX_BUILD_DIRECTORY
try {
    $env:VEX_BUILD_DIRECTORY="$root/build/v453_soc"
    & "$PSScriptRoot/../release_v452/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.5.3 hardware build failed' }
    & "$PSScriptRoot/build_firmware.ps1"
    if ($LASTEXITCODE) { throw 'V4.5.3 firmware build failed' }
} finally { $env:VEX_BUILD_DIRECTORY=$previous }
