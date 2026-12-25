param([string]$OutputDirectory = '',
      [string]$Llvm = 'D:/toolsBig/llvm/llvm23-control/clang+llvm-23.1.5-x86_64-pc-windows-msvc/bin')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
if (!$OutputDirectory) { $OutputDirectory = "$root/build/v4835_firmware" }
$previous = $env:VEX_SINGLE_TIMER
$simple = $env:VEX_SIMPLE_TIMER
try {
    $env:VEX_SIMPLE_TIMER = $null
    if ((& "$Llvm/clang.exe" --version | Select-Object -First 1) -notmatch 'clang version 23\.1\.5') { throw 'Use LLVM 23.1.5 for matched CoreMark' }
    $env:VEX_SINGLE_TIMER = '1'
    foreach ($n in @(100,50000)) {
        & "$root/script/release_v442/build_dhrystone.ps1" -V26 -Iterations $n -GpRelax -TimerCount -RamResult -OutputDirectory "$OutputDirectory/dhrystone_$n"
        if ($LASTEXITCODE) { throw "Dhrystone build failed" }
    }
    & "$root/script/release_v442/build_coremark_clang.ps1" -Llvm $Llvm -GpRelax -TimerCount -RamResult -OutputDirectory "$OutputDirectory/coremark"
    if ($LASTEXITCODE) { throw 'CoreMark build failed' }
    if ((Get-FileHash "$OutputDirectory/coremark/coremark.bin").Hash -ne (Get-FileHash "$root/tests/coremark/reference/coremark_single.bin").Hash) { throw 'CoreMark image mismatch' }
    Write-Output "Firmware images built in $OutputDirectory"
} finally { $env:VEX_SIMPLE_TIMER = $simple; $env:VEX_SINGLE_TIMER = $previous }
