param(
    [Parameter(Mandatory)][string]$RtlDirectory,
    [ValidateSet('timer_a')][string[]]$Tests = @('timer_a')
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$rtlDir = (Resolve-Path $RtlDirectory).Path
$rtl = Join-Path $rtlDir 'MuraxJtag.v'
$model = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$bin = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin'
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
$variant = Split-Path (Split-Path $rtlDir -Parent) -Leaf
foreach ($test in $Tests) {
    $out = Join-Path $root "build/v423_tests/$variant/$test"
    New-Item -ItemType Directory -Force $out | Out-Null
    & "$bin/riscv-none-elf-gcc.exe" '-march=rv32i_zmmul' '-mabi=ilp32' '-mno-relax' '-nostdlib' '-Wl,--no-relax' '-T' "$root/tests/dhrystone/split4k.ld" "$PSScriptRoot/$test.S" '-o' "$out/test.elf"
    if ($LASTEXITCODE) { throw "$test GCC failed" }
    & "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$out/test.elf" "$out/test.bin"
    if ($LASTEXITCODE) { throw "$test objcopy failed" }
    & python -B "$root/script/harvard/prepare_split4k.py" "$out/test.bin" $out
    if ($LASTEXITCODE) { throw "$test image preparation failed" }
    Get-ChildItem $rtlDir -Filter '*.bin' -File | Copy-Item -Destination $out -Force
    Push-Location $out
    try {
        & iverilog -g2012 -s harvard_dhrystone_tb -o test.vvp $rtl $model "$root/tests/harvard/dhrystone_v25_tb.v" *> compile.log
        if ($LASTEXITCODE) { throw "$test simulation compile failed, see $out/compile.log" }
        & vvp test.vvp *> run.log
        if ($LASTEXITCODE -or (Select-String run.log -Pattern '^ERROR:|^FATAL:' -Quiet) -or !(Select-String run.log -Pattern 'PASS Dhrystone cycles=1' -Quiet)) {
            throw "$test simulation failed, see $out/run.log"
        }
        Write-Output "PASS $variant $test ($out/run.log)"
    } finally { Pop-Location }
}
