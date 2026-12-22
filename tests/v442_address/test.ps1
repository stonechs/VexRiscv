param([string]$RtlDirectory = 'build/v442_soc/generated')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path.Replace('\','/')
$rtl = (Resolve-Path $RtlDirectory).Path.Replace('\','/')
$out = "$root/build/v442_address_validation"
New-Item -ItemType Directory -Force $out | Out-Null
$gcc = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin/riscv-none-elf-gcc.exe'
$obj = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin/riscv-none-elf-objcopy.exe'
$prim = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
Push-Location $root
try {
    & $gcc '-march=rv32i' '-mabi=ilp32' '-nostdlib' '-Wl,-Ttext=0,--no-relax' "$PSScriptRoot/address.S" '-o' "$out/test.elf"
    if ($LASTEXITCODE) { throw 'Assembly failed' }
    & $obj '-O' 'binary' "$out/test.elf" "$out/test.bin"
    if ($LASTEXITCODE) { throw 'Objcopy failed' }
    & python -B "$root/script/harvard/prepare_split4k.py" "$out/test.bin" $out
    if ($LASTEXITCODE) { throw 'Image preparation failed' }
    Get-ChildItem $rtl -Filter '*.bin' -File | Copy-Item -Destination $out -Force
    & iverilog -g2012 -s address_tb -o "$out/test.vvp" "$rtl/MuraxJtag.v" $prim "$PSScriptRoot/address_tb.v" *> "$out/compile.log"
    if ($LASTEXITCODE) { throw "Compilation failed, see $out/compile.log" }
    Push-Location $out
    try {
        $result = & vvp test.vvp 2>&1
        $code = $LASTEXITCODE
        $result | Set-Content run.log
        $result
        if ($code -or !($result -match 'PASS CPU RAM/GPIO/Timer/Mailbox')) { throw "Simulation failed, see $out/run.log" }
    } finally { Pop-Location }
} finally { Pop-Location }
