$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$generated = Join-Path $root 'build/v31_soc/generated'
$obj = Join-Path $root 'build/separate_iram_ports_obj'
$suite = 'C:/Users/maco/AppData/Local/oss-cad-suite'
$model = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$oldPath = $env:PATH
$oldVerilatorRoot = $env:VERILATOR_ROOT
try {
    $env:PATH = "C:/Program Files/Git/usr/bin;$suite/bin;$suite/lib;$env:PATH"
    $env:VERILATOR_ROOT = "$suite/share/verilator"
    $make = (Get-Command make.exe -ErrorAction Stop).Source
    Push-Location $generated
    try {
        & "$suite/bin/verilator_bin.exe" '--cc' '--timing' '--main' '--exe' '--Mdir' $obj '--top-module' 'separate_iram_ports_tb' '-Wno-fatal' 'MuraxJtag.v' $model "$root/tests/harvard/separate_iram_ports_tb.v"
        if ($LASTEXITCODE) { throw 'Verilator generation failed' }
        & $make '-C' $obj '-f' 'Vseparate_iram_ports_tb.mk' '-j4' 'USER_CPPFLAGS=-std=gnu++17'
        if ($LASTEXITCODE) { throw 'Fetch test compilation failed' }
        $result = & "$obj/Vseparate_iram_ports_tb.exe" 2>&1
        $result
        if ($LASTEXITCODE -or !($result -match 'PASS separate_iram_ports_tb')) { throw 'Fetch test failed' }
    } finally { Pop-Location }
} finally {
    $env:PATH = $oldPath
    $env:VERILATOR_ROOT = $oldVerilatorRoot
}
