param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$root=(Resolve-Path "$PSScriptRoot/../..").Path
$previous=$env:VEX_BUILD_DIRECTORY
$oldShift=$env:VEX_MUL_SHIFT
$oldRelease=$env:VEX_RELEASE_V46
try {
    $env:VEX_MUL_SHIFT='1'
    $env:VEX_RELEASE_V46='1'
    $env:VEX_BUILD_DIRECTORY="$root/build/v46_soc"
    & "$PSScriptRoot/../release_v452/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.6 hardware build failed' }
    & "$PSScriptRoot/build_firmware.ps1"
    if ($LASTEXITCODE) { throw 'V4.6 firmware build failed' }
} finally { $env:VEX_BUILD_DIRECTORY=$previous; $env:VEX_MUL_SHIFT=$oldShift; $env:VEX_RELEASE_V46=$oldRelease }
