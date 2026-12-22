param([switch]$Boot, [switch]$Waveform, [ValidatePattern('^v28[a-zA-Z0-9_]*_soc$|^v28_soc$')][string]$SocName = 'v28_soc')
$ErrorActionPreference = 'Stop'
$waveArgs = if ($Waveform) { @('+WAVEFORM') } else { @() }
$r = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
$spModel = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$bin = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin'
$gen = "$r/build/$SocName/generated"
$out = if ($SocName -eq 'v28_soc') { "$r/build/v28-regression" } else { "$r/build/${SocName}_regression" }
if (!(Test-Path "$gen/MuraxJtag.v")) { throw 'Run script/release_v28/build.ps1 first' }
& "$r/tests/dhrystone/build.ps1" -Iterations 100 -V26
if ($LASTEXITCODE) { throw 'Firmware build failed' }
New-Item -ItemType Directory -Force $out, "$out/directed", "$out/muldiv" | Out-Null
Copy-Item "$gen/MuraxJtag.v" $out -Force
Get-ChildItem $gen -Filter '*.bin' -File | Copy-Item -Destination $out -Force
Get-ChildItem $gen -Filter '*.bin' -File | Copy-Item -Destination "$out/directed" -Force
Get-ChildItem $gen -Filter '*.bin' -File | Copy-Item -Destination "$out/muldiv" -Force
& "$bin/riscv-none-elf-gcc.exe" '-march=rv32i' '-mabi=ilp32' '-mno-relax' '-nostdlib' '-Wl,--no-relax' '-T' "$r/tests/dhrystone/split4k.ld" "$r/tests/harvard/load_v23.S" '-o' "$out/load.elf"
if ($LASTEXITCODE) { throw 'Directed build failed' }
& "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$out/load.elf" "$out/load.bin"
if ($LASTEXITCODE) { throw 'objcopy failed' }
& python -B "$r/script/harvard/prepare_split4k.py" "$r/build/dhrystone/split4k/selectbuiltin/relax/o3/noinline/word/zmmul/run-100/dhrystone.bin" $out
if ($LASTEXITCODE) { throw 'Dhrystone lanes failed' }
& python -B "$r/script/harvard/prepare_split4k.py" "$out/load.bin" "$out/directed"
if ($LASTEXITCODE) { throw 'Directed lanes failed' }
& "$bin/riscv-none-elf-gcc.exe" '-march=rv32i_zmmul' '-mabi=ilp32' '-mno-relax' '-nostdlib' '-Wl,--no-relax' '-T' "$r/tests/dhrystone/split4k.ld" "$r/tests/v26/mulonly.S" '-o' "$out/muldiv.elf"
if ($LASTEXITCODE) { throw 'Zmmul directed build failed' }
& "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$out/muldiv.elf" "$out/muldiv.bin"
if ($LASTEXITCODE) { throw 'Zmmul objcopy failed' }
& python -B "$r/script/harvard/prepare_split4k.py" "$out/muldiv.bin" "$out/muldiv"
if ($LASTEXITCODE) { throw 'Zmmul lanes failed' }
Push-Location $out
try {
  & iverilog '-g2012' '-s' 'harvard_dhrystone_tb' '-o' 'dh.vvp' 'MuraxJtag.v' $spModel "$r/tests/harvard/dhrystone_v25_tb.v"
  if ($LASTEXITCODE) { throw 'Dhrystone compile failed' }
  $result = & vvp 'dh.vvp' @waveArgs 2>&1
  $result
  if ($LASTEXITCODE -or !($result -match 'PASS Dhrystone cycles=') -or ($result -match 'ERROR:')) { throw 'Dhrystone failed' }
  Push-Location muldiv
  try {
    & iverilog '-g2012' '-s' 'harvard_dhrystone_tb' '-o' 'm.vvp' '../MuraxJtag.v' $spModel "$r/tests/v26/mulonly_tb.v"
    if ($LASTEXITCODE) { throw 'Zmmul compile failed' }
    $result = & vvp 'm.vvp' @waveArgs 2>&1
    $result
    if ($LASTEXITCODE -or !($result -match 'PASS Zmmul checks=1') -or ($result -match 'ERROR:')) { throw 'Zmmul directed failed' }
  } finally { Pop-Location }
  Push-Location directed
  try {
    $result = & vvp '../dh.vvp' @waveArgs 2>&1
    $result
    if ($LASTEXITCODE -or !($result -match 'PASS Dhrystone cycles=1') -or ($result -match 'ERROR:')) { throw 'Directed test failed' }
  } finally { Pop-Location }
  # Check formatted Load and shift dependencies with the V2.7 RTL.
  $dep = "$out/dependencies"
  New-Item -ItemType Directory -Force $dep | Out-Null
  Get-ChildItem $gen -Filter '*.bin' -File | Copy-Item -Destination $dep -Force
  & "$bin/riscv-none-elf-gcc.exe" '-march=rv32i' '-mabi=ilp32' '-mno-relax' '-nostdlib' '-Wl,--no-relax' '-T' "$r/tests/dhrystone/split4k.ld" "$r/tests/bypass_cf4/directed.S" '-o' "$dep/directed.elf"
  if ($LASTEXITCODE) { throw 'Dependency test build failed' }
  & "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$dep/directed.elf" "$dep/directed.bin"
  if ($LASTEXITCODE) { throw 'Dependency objcopy failed' }
  & python -B "$r/script/harvard/prepare_split4k.py" "$dep/directed.bin" $dep
  if ($LASTEXITCODE) { throw 'Dependency image failed' }
  Push-Location $dep
  try {
    & iverilog '-g2012' '-s' 'bypass_cf4_tb' '-o' 'dep.vvp' '../MuraxJtag.v' $spModel "$r/tests/bypass_cf4/tb.v"
    if ($LASTEXITCODE) { throw 'Dependency test compile failed' }
    $result = & vvp 'dep.vvp' @waveArgs 2>&1
    $result
    if ($LASTEXITCODE -or !($result -match 'PASS firmware') -or ($result -match 'ERROR:')) { throw 'Dependency test failed' }
  } finally { Pop-Location }
  & iverilog '-g2012' '-s' 'loader_split_tb' '-o' 'loader.vvp' 'MuraxJtag.v' $spModel "$r/tests/harvard/loader_v25_tb.v"
  if ($LASTEXITCODE) { throw 'Loader compile failed' }
  & vvp 'loader.vvp' @waveArgs
  if ($LASTEXITCODE) { throw 'Loader failed' }
  & iverilog '-g2012' '-s' 'jtag_user1_word_loader_sync_tb' '-o' 'jtag.vvp' 'MuraxJtag.v' $spModel "$r/src/jtag/jtag_user1_word_loader_ram.v" "$r/src/jtag/jtag_user1_word_loader_sync_ip.v" "$r/tests/jtag/murax_jtag_v23_tb.v"
  if ($LASTEXITCODE) { throw 'JTAG compile failed' }
  $result = & vvp 'jtag.vvp' @waveArgs 2>&1
  $result | Set-Content 'jtag.log'
  if ($LASTEXITCODE -or !($result -match 'PASS jtag_user1_word_loader_sync_tb')) { throw 'JTAG failed' }
  Write-Output 'PASS JTAG USER1/USER2'
  if ($Boot) {
    & "$bin/riscv-none-elf-gcc.exe" '-march=rv32i' '-mabi=ilp32' '-mno-relax' '-nostdlib' '-Wl,--no-relax' '-DVEX_VERIFY_SHORT_BOOT' '-T' "$r/tests/dhrystone/split4k.ld" "$r/tests/boot/v23_led.S" '-o' 'boot-short.elf'
    if ($LASTEXITCODE) { throw 'Short boot build failed' }
    & "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' 'boot-short.elf' 'boot-short.bin'
    if ($LASTEXITCODE) { throw 'Short boot objcopy failed' }
    & python -B "$r/script/harvard/prepare_split4k.py" 'boot-short.bin' 'boot-short'
    if ($LASTEXITCODE) { throw 'Short boot image preparation failed' }
    & iverilog '-g2012' '-DVEX_VERIFY_SHORT_BOOT' '-s' 'boot_v25_tb' '-o' 'boot.vvp' 'MuraxJtag.v' $spModel "$r/tests/harvard/boot_v25_tb.v"
    if ($LASTEXITCODE) { throw 'Boot compile failed' }
    $result = & vvp 'boot.vvp' @waveArgs 2>&1
    $result
    if ($LASTEXITCODE -or !($result -match 'PASS V25 accelerated boot LED toggle')) { throw 'Boot failed' }
  }
  & python -B "$r/tests/jtag/test_host.py"
  if ($LASTEXITCODE) { throw 'Host tests failed' }
} finally { Pop-Location }
