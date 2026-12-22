param([string]$Generated = 'build/v31_soc/generated')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$gen = (Resolve-Path (Join-Path $root $Generated)).Path
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
$model = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
Push-Location $gen
try {
    $out = Join-Path $root 'build/guard-directed.vvp'
    & iverilog '-g2012' '-s' 'bus_loader_guard_tb' '-o' $out 'MuraxJtag.v' $model "$root/tests/harvard/bus_loader_guard_tb.v"
    if ($LASTEXITCODE) { throw 'Guard test compilation failed' }
    & vvp $out
    if ($LASTEXITCODE) { throw 'Guard test failed' }
    $out = Join-Path $root 'build/guard-jtag.vvp'
    & iverilog '-g2012' '-s' 'jtag_user1_word_loader_sync_tb' '-o' $out 'MuraxJtag.v' $model `
        "$root/src/jtag/jtag_user1_word_loader_ram.v" "$root/src/jtag/jtag_user1_word_loader_sync_ip.v" "$root/tests/jtag/murax_jtag_v23_tb.v"
    if ($LASTEXITCODE) { throw 'JTAG test compilation failed' }
    & vvp $out
    if ($LASTEXITCODE) { throw 'JTAG test failed' }
} finally { Pop-Location }
