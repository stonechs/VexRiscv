param(
    [Parameter(Mandatory)][string]$OutputDirectory,
    [string]$Llvm = 'D:/toolsBig/llvm/llvm23-control/clang+llvm-23.1.5-x86_64-pc-windows-msvc/bin'
)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_SINGLE_TIMER
$simple = $env:VEX_SIMPLE_TIMER
try {
    $env:VEX_SIMPLE_TIMER = $null
    $env:VEX_SINGLE_TIMER = '1'
    & "$PSScriptRoot/../release_v442/build_dhrystone.ps1" -V26 -Rv32e -Iterations 100 -GpRelax -TimerCount -RamResult -OutputDirectory "$OutputDirectory/dhrystone_100"
    & "$PSScriptRoot/../release_v442/build_coremark_clang.ps1" -Llvm $Llvm -Rv32e -Optimization O3 -CompactMatrixInit -GpRelax -TimerCount -RamResult -OutputDirectory "$OutputDirectory/coremark"
    Copy-Item "$OutputDirectory/dhrystone_100/dhrystone.bin" "$OutputDirectory/dhrystone_100.bin" -Force
    Copy-Item "$OutputDirectory/coremark/coremark.bin" "$OutputDirectory/coremark.bin" -Force
} finally {
    $env:VEX_SIMPLE_TIMER = $simple
    $env:VEX_SINGLE_TIMER = $previous
}
