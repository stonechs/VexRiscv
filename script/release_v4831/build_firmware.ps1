param([string]$OutputDirectory = '')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
if (!$OutputDirectory) { $OutputDirectory = "$root/build/v4831_firmware" }
$previous = $env:VEX_SINGLE_TIMER
try {
    $env:VEX_SINGLE_TIMER = '1'
    foreach ($n in @(100,50000)) {
        & "$root/script/release_v442/build_dhrystone.ps1" -V26 -Iterations $n -GpRelax -TimerCount -RamResult -OutputDirectory "$OutputDirectory/dhrystone_$n"
        if ($LASTEXITCODE) { throw "Dhrystone build failed" }
    }
    & "$root/script/release_v442/build_coremark_clang.ps1" -GpRelax -TimerCount -RamResult -OutputDirectory "$OutputDirectory/coremark"
    if ($LASTEXITCODE) { throw 'CoreMark build failed' }
    Write-Output "Firmware images built in $OutputDirectory"
} finally { $env:VEX_SINGLE_TIMER = $previous }
