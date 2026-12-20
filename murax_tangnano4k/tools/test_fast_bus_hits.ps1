param([string]$Generated = 'build/v31_soc/generated')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$gen = (Resolve-Path (Join-Path $root $Generated)).Path
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
$model = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$out = Join-Path $root 'build/fast-hit-rtl-test.vvp'
Push-Location $gen
try {
    & iverilog '-g2012' '-s' 'tb_rtl' '-o' $out "$gen/MuraxJtag.v" $model "$root/tests/harvard/fast_bus_hits_rtl_tb.v"
    if ($LASTEXITCODE) { throw 'RTL test compilation failed' }
    & vvp $out
    if ($LASTEXITCODE) { throw 'RTL hit test failed' }
} finally { Pop-Location }
