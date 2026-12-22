param([Parameter(Mandatory=$true)][string]$Firmware,
      [string]$Suite='C:/Users/maco/AppData/Local/oss-cad-suite')
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$firm=(Resolve-Path -LiteralPath $Firmware).Path
$sim=Join-Path $root 'build/wordwrite_coremark_repeat'
$prim='C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$rtl=Join-Path $root 'build/v445_soc/generated'
New-Item -ItemType Directory -Force $sim | Out-Null
Get-ChildItem $rtl -Filter '*.bin' | Copy-Item -Destination $sim -Force
& python -B "$root/script/harvard/prepare_split4k.py" $firm $sim
if($LASTEXITCODE){throw 'Image preparation failed'}
$env:PATH="$Suite/bin;$Suite/lib;C:/Program Files/Git/usr/bin;$env:PATH"
$env:VERILATOR_ROOT="$Suite/share/verilator"
& "$Suite/bin/verilator_bin.exe" --cc --timing --main --exe --Mdir "$sim/obj" --top-module coremark_v25_tb -Wno-fatal "$rtl/MuraxJtag.v" $prim "$root/tests/coremark/coremark_word_tb.v" *> "$sim/verilate.log"
if($LASTEXITCODE){throw 'Verilator failed'}
& make.exe -C "$sim/obj" -f Vcoremark_v25_tb.mk -j4 'USER_CPPFLAGS=-std=gnu++17' *> "$sim/compile.log"
if($LASTEXITCODE){throw 'Compile failed'}
Push-Location $sim
try {
 & './obj/Vcoremark_v25_tb.exe' *> simulation.log
 if($LASTEXITCODE -or !(Select-String simulation.log -Pattern 'PASS CoreMark CRC' -Quiet)){throw 'CoreMark failed'}
 Get-Content simulation.log -Tail 7
} finally {Pop-Location}
