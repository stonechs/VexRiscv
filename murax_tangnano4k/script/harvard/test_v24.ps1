param([switch]$Boot)
$ErrorActionPreference = 'Stop'
$r = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
$spModel = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$bin = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin'
$gen = "$r/build/jtag_harvard_three_stage_alu_fast_addr_sel_study_targetstatic_valid_retime_ras_1_v24_no_uart/generated"
$out = "$r/build/v24-regression"
if (!(Test-Path "$gen/MuraxJtag.v")) { throw 'Run build.ps1 -V24 first' }
& "$r/tests/dhrystone/build.ps1" -Iterations 100 -V24
if ($LASTEXITCODE) { throw 'Firmware build failed' }
New-Item -ItemType Directory -Force $out, "$out/directed" | Out-Null
Copy-Item "$gen/MuraxJtag.v" $out -Force
Get-ChildItem $gen -Filter '*.bin' -File | Copy-Item -Destination $out -Force
Get-ChildItem $gen -Filter '*.bin' -File | Copy-Item -Destination "$out/directed" -Force
& "$bin/riscv-none-elf-gcc.exe" '-march=rv32i' '-mabi=ilp32' '-mno-relax' '-nostdlib' '-Wl,--no-relax' '-T' "$r/tests/dhrystone/split4k.ld" "$r/tests/harvard/load_v23.S" '-o' "$out/load.elf"
if ($LASTEXITCODE) { throw 'Directed build failed' }
& "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$out/load.elf" "$out/load.bin"
if ($LASTEXITCODE) { throw 'objcopy failed' }
& python -B "$r/script/harvard/prepare_split4k.py" "$r/build/dhrystone/split4k/selectbuiltin/relax/o3/noinline/word/run-100/dhrystone.bin" $out
if ($LASTEXITCODE) { throw 'Dhrystone lanes failed' }
& python -B "$r/script/harvard/prepare_split4k.py" "$out/load.bin" "$out/directed"
if ($LASTEXITCODE) { throw 'Directed lanes failed' }
Push-Location $out
try {
  & iverilog '-g2012' '-s' 'harvard_dhrystone_tb' '-o' 'dh.vvp' 'MuraxJtag.v' $spModel "$r/tests/harvard/dhrystone_v23_tb.v"
  if ($LASTEXITCODE) { throw 'Dhrystone compile failed' }
  $result = & vvp 'dh.vvp' 2>&1
  $result
  if ($LASTEXITCODE -or !($result -match 'PASS Dhrystone cycles=') -or ($result -match 'ERROR:')) { throw 'Dhrystone failed' }
  Push-Location directed
  try {
    $result = & vvp '../dh.vvp' 2>&1
    $result
    if ($LASTEXITCODE -or !($result -match 'PASS Dhrystone cycles=1') -or ($result -match 'ERROR:')) { throw 'Directed test failed' }
  } finally { Pop-Location }
  & iverilog '-g2012' '-s' 'loader_split_tb' '-o' 'loader.vvp' 'MuraxJtag.v' $spModel "$r/tests/harvard/loader_split_tb.v"
  if ($LASTEXITCODE) { throw 'Loader compile failed' }
  & vvp 'loader.vvp'
  if ($LASTEXITCODE) { throw 'Loader failed' }
  & iverilog '-g2012' '-s' 'jtag_user1_word_loader_sync_tb' '-o' 'jtag.vvp' 'MuraxJtag.v' $spModel "$r/src/jtag/jtag_user1_word_loader_ram.v" "$r/src/jtag/jtag_user1_word_loader_sync_ip.v" "$r/tests/jtag/murax_jtag_v23_tb.v"
  if ($LASTEXITCODE) { throw 'JTAG compile failed' }
  $result = & vvp 'jtag.vvp' 2>&1
  $result | Set-Content 'jtag.log'
  if ($LASTEXITCODE -or !($result -match 'PASS jtag_user1_word_loader_sync_tb')) { throw 'JTAG failed' }
  Write-Output 'PASS JTAG USER1/USER2'
  if ($Boot) {
    & iverilog '-g2012' '-s' 'boot_v23_tb' '-o' 'boot.vvp' 'MuraxJtag.v' $spModel "$r/tests/harvard/boot_v23_tb.v"
    if ($LASTEXITCODE) { throw 'Boot compile failed' }
    $result = & vvp 'boot.vvp' 2>&1
    $result
    if ($LASTEXITCODE -or !($result -match 'PASS V23 boot LED toggle')) { throw 'Boot failed' }
  }
  & python -B "$r/tests/jtag/test_host.py"
  if ($LASTEXITCODE) { throw 'Host tests failed' }
} finally { Pop-Location }
