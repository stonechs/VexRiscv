$ErrorActionPreference = 'Stop'
$root=(Resolve-Path "$PSScriptRoot/../..").Path
foreach ($n in @(100,50000)) {
    & "$root/script/release_v442/build_dhrystone.ps1" -V26 -Iterations $n -GpRelax -OutputDirectory "$root/build/v453_firmware/dhrystone_$n"
    if ($LASTEXITCODE) { throw "Dhrystone $n build failed" }
}
& "$root/script/release_v442/build_coremark_clang.ps1" -GpRelax -OutputDirectory "$root/build/v453_firmware/coremark"
if ($LASTEXITCODE) { throw 'CoreMark build failed' }
