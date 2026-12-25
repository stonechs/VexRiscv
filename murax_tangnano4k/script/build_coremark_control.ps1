param(
    [Parameter(Mandatory)][string]$Llvm,
    [string]$OutputDirectory = ''
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
if (!$OutputDirectory) { $OutputDirectory = "$root/build/coremark_control_firmware" }
$version = (& "$Llvm/clang.exe" --version | Select-Object -First 1)
if ($LASTEXITCODE -or $version -notmatch 'clang version 23\.1\.5') {
    throw "LLVM 23.1.5 required, found $version"
}
$oldSimple = $env:VEX_SIMPLE_TIMER
$oldSingle = $env:VEX_SINGLE_TIMER
try {
    foreach ($mode in @('original','simple','single')) {
        $env:VEX_SIMPLE_TIMER = if ($mode -eq 'simple') { '1' } else { $null }
        $env:VEX_SINGLE_TIMER = if ($mode -eq 'single') { '1' } else { $null }
        & "$PSScriptRoot/release_v442/build_coremark_clang.ps1" -GpRelax -TimerCount -RamResult -Optimization O3 -Llvm $Llvm -OutputDirectory "$OutputDirectory/$mode"
        if ($LASTEXITCODE) { throw "CoreMark build failed for $mode" }
    }
} finally {
    $env:VEX_SIMPLE_TIMER = $oldSimple
    $env:VEX_SINGLE_TIMER = $oldSingle
}
