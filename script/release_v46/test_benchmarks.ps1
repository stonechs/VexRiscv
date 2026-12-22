param(
    [string]$Suite='C:/Users/maco/AppData/Local/oss-cad-suite',
    [string]$RtlDirectory='',
    [string]$FirmwareDirectory='',
    [string]$SimulationDirectory=''
)
$ErrorActionPreference='Stop'
$root=(Resolve-Path "$PSScriptRoot/../..").Path.Replace('\','/')
if (!$RtlDirectory) { $RtlDirectory="$root/build/v46_soc/generated" }
if (!$FirmwareDirectory) { $FirmwareDirectory="$root/build/v46_firmware" }
$rtl=(Resolve-Path -LiteralPath $RtlDirectory).Path.Replace('\','/')
$firm=(Resolve-Path -LiteralPath $FirmwareDirectory).Path.Replace('\','/')
$sim=if ($SimulationDirectory) { $SimulationDirectory } else { "$root/build/v46_bench_sim" }
New-Item -ItemType Directory -Force -Path $sim | Out-Null
$env:PATH="$Suite/bin;$Suite/lib;C:/Program Files/Git/usr/bin;$env:PATH"
$env:VERILATOR_ROOT="$Suite/share/verilator"
$prim='C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
& "$Suite/bin/verilator_bin.exe" --cc --timing --main --exe --Mdir "$sim/obj" --top-module benchmark_ram_tb -Wno-fatal "$rtl/MuraxJtag.v" $prim "$root/tests/benchmarks/benchmark_ram_tb.v" *> "$sim/verilate.log"
if ($LASTEXITCODE) { throw 'Verilator failed' }
& make.exe -C "$sim/obj" -f Vbenchmark_ram_tb.mk -j4 'USER_CPPFLAGS=-std=gnu++17' *> "$sim/compile.log"
if ($LASTEXITCODE) { throw 'Compilation failed' }
$cases=@(
    @('dhrystone_100',"$firm/dhrystone_100/dhrystone.bin"),
    @('coremark',"$firm/coremark/coremark.bin")
)
foreach ($case in $cases) {
    $dir="$sim/$($case[0])"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Copy-Item -LiteralPath "$rtl/MuraxJtag.v_toplevel_system_instructionRam_ram.bin" -Destination $dir -Force
    & python -B "$root/script/harvard/prepare_split4k.py" $case[1] $dir
    if ($LASTEXITCODE) { throw 'Image preparation failed' }
    Push-Location $dir
    try {
        & "$sim/obj/Vbenchmark_ram_tb.exe" *> simulation.log
        if ($LASTEXITCODE -or !(Select-String simulation.log -Pattern 'PASS benchmark cycles=' -Quiet)) { throw 'Benchmark failed' }
        Write-Output "$($case[0]) $(Select-String simulation.log -Pattern 'PASS benchmark cycles=')"
    } finally { Pop-Location }
}
