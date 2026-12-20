$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path.Replace('\', '/')
$rtl = "$root/build/v31_soc/generated/MuraxJtag.v"
$sim = "$root/build/v293_coremark_clang_compact_o3/simulation-verilator"
$suite = 'C:/Users/maco/AppData/Local/oss-cad-suite'
$prim = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$obj = "$root/build/fast-hit-monitor-obj"
if (!(Test-Path "$sim/i0.hex")) { throw 'Run the standard CoreMark test first' }
$oldPath = $env:PATH
$oldRoot = $env:VERILATOR_ROOT
try {
    $env:PATH = "$suite/bin;$suite/lib;C:/Program Files/Git/usr/bin;$env:PATH"
    $env:VERILATOR_ROOT = "$suite/share/verilator"
    & "$suite/bin/verilator_bin.exe" '--cc' '--timing' '--main' '--exe' '--Mdir' $obj '--top-module' 'tb_check' '-Wno-fatal' $rtl $prim "$root/tests/coremark/coremark_v25_tb.v" "$root/tests/coremark/fast_bus_hits_check.v" *> "$root/build/fast-hit-monitor-verilate.log"
    if ($LASTEXITCODE) { throw 'Verilator generation failed' }
    & make.exe '-C' $obj '-f' 'Vtb_check.mk' '-j4' 'USER_CPPFLAGS=-std=gnu++17' *> "$root/build/fast-hit-monitor-compile.log"
    if ($LASTEXITCODE) { throw 'C++ build failed' }
    Push-Location $sim
    try {
        $result = & "$obj/Vtb_check.exe" 2>&1
        $code = $LASTEXITCODE
        $result | Set-Content "$root/build/fast-hit-monitor.log"
        $result
        if ($code -or !($result -match 'PASS CoreMark CRC cycles=')) { throw 'Monitor test failed' }
    } finally { Pop-Location }
} finally {
    $env:PATH = $oldPath
    $env:VERILATOR_ROOT = $oldRoot
}
