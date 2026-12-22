param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
$oldWidth = $env:VEX_TARGET_WIDTH
$oldSbt = $env:VEX_SBT_DIRECTORY
$oldMul = $env:VEX_MUL_EX
try {
    $env:VEX_TARGET_WIDTH = '14'
    $env:VEX_MUL_EX = '0'
    $env:VEX_SBT_DIRECTORY = "$root/build/v462_sbt"
    & "$root/script/release_v46/build.ps1" -GenerateOnly:$GenerateOnly -HardwareOnly -OutputDirectory "$root/build/v462_soc"
    if ($LASTEXITCODE) { throw 'V4.6.2 hardware build failed' }
    if (!$GenerateOnly) {
        & "$root/script/release_v46/build_firmware.ps1" -OutputDirectory "$root/build/v462_firmware"
        if ($LASTEXITCODE) { throw 'V4.6.2 firmware build failed' }
    }
} finally {
    $env:VEX_TARGET_WIDTH = $oldWidth
    $env:VEX_SBT_DIRECTORY = $oldSbt
    $env:VEX_MUL_EX = $oldMul
}
