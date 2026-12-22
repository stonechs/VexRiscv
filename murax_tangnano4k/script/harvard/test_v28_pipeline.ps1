param([string]$Generated = 'build/v28_soc/generated')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$gen = (Resolve-Path (Join-Path $root $Generated)).Path
if (!(Test-Path "$gen/MuraxJtag.v")) { throw 'Generate inferred RTL first' }
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
$model = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$bin = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin'
$out = Join-Path $root 'build/v28_pipeline_shift_test'
New-Item -ItemType Directory -Force $out, "$out/dhrystone", "$out/directed", "$out/exhaustive" | Out-Null
& "$root/tests/dhrystone/build.ps1" -Iterations 100 -V26
if ($LASTEXITCODE) { throw 'Dhrystone build failed' }
$dh = "$root/build/dhrystone/split4k/selectbuiltin/relax/o3/noinline/word/zmmul/run-100/dhrystone.bin"
& python -B "$root/script/harvard/prepare_split4k.py" $dh "$out/dhrystone"
if ($LASTEXITCODE) { throw 'Dhrystone lanes failed' }
foreach ($case in @('directed','exhaustive')) {
  & "$bin/riscv-none-elf-gcc.exe" '-march=rv32i' '-mabi=ilp32' '-mno-relax' '-nostdlib' '-Wl,--no-relax' '-T' "$root/tests/dhrystone/split4k.ld" "$root/tests/v28_pipeline_shift/$case.S" '-o' "$out/$case.elf"
  if ($LASTEXITCODE) { throw "$case compile failed" }
  & "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$out/$case.elf" "$out/$case.bin"
  if ($LASTEXITCODE) { throw "$case objcopy failed" }
  & python -B "$root/script/harvard/prepare_split4k.py" "$out/$case.bin" "$out/$case"
  if ($LASTEXITCODE) { throw "$case lanes failed" }
}
Copy-Item "$gen/MuraxJtag.v" $out -Force
foreach ($case in @('dhrystone','directed','exhaustive')) {
  Get-ChildItem $gen -Filter '*.bin' -File | Copy-Item -Destination "$out/$case" -Force
}
Push-Location $out
try {
  & iverilog -g2012 -s harvard_dhrystone_tb -o dh.vvp MuraxJtag.v $model "$root/tests/harvard/dhrystone_v25_tb.v" *> dh-compile.log
  if ($LASTEXITCODE) { throw 'Dhrystone RTL compile failed' }
  & iverilog -g2012 -s pipeline_shift_tb -s pipeline_monitor -o directed.vvp MuraxJtag.v $model "$root/tests/v28_pipeline_shift/tb.v" "$root/tests/v28_pipeline_shift/monitor.v" *> directed-compile.log
  if ($LASTEXITCODE) { throw 'Directed RTL compile failed' }
  foreach ($case in @('dhrystone','directed','exhaustive')) {
    Push-Location $case
    try {
      $exe = if ($case -eq 'dhrystone') { '../dh.vvp' } else { '../directed.vvp' }
      $pattern = if ($case -eq 'dhrystone') { 'PASS Dhrystone cycles=' } else { 'PASS firmware result=1' }
      $result = & vvp $exe 2>&1
      $result | Set-Content "../$case.log"
      $result
      if ($LASTEXITCODE -or !($result -match $pattern) -or ($result -match 'ERROR:')) { throw "$case failed" }
      if ($case -eq 'directed' -and !($result -match 'PIPE SHIFT accepted=[1-9][0-9]* consecutive=[1-9][0-9]* independent=[1-9][0-9]* overlap=[1-9][0-9]*')) { throw 'Missing consecutive independent shift coverage' }
    } finally { Pop-Location }
  }
} finally { Pop-Location }
