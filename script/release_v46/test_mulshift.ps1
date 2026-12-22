param([string]$RtlDirectory = '', [string]$SimulationDirectory = '', [string]$OutputDirectory = '')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path.Replace('\', '/')
if (!$RtlDirectory) { $RtlDirectory = "$root/build/v46_soc/generated" }
$bin = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin'
$out = if ($OutputDirectory) { $OutputDirectory } else { "$root/build/mulshift_directed" }
New-Item -ItemType Directory -Force $out | Out-Null
& python -B "$root/tests/mulshift/make_cases.py" "$out/cases.inc"
if ($LASTEXITCODE) { throw 'Case generation failed' }
foreach ($case in @('mulshift', 'exhaustive')) {
  if ($case -eq 'exhaustive') {
    $source = "$out/exhaustive.S"
    $text = (Get-Content "$root/tests/v28_pipeline_shift/exhaustive.S" -Raw).Replace('0xf0030000', '0x00002000')
    [IO.File]::WriteAllText($source, $text)
  } else {
    $source = "$out/mulshift.S"
    $text = (Get-Content "$root/tests/mulshift/directed.S" -Raw).Replace('0xd0000000', '0x00002000')
    [IO.File]::WriteAllText($source, $text)
  }
  & "$bin/riscv-none-elf-gcc.exe" '-march=rv32im' '-mabi=ilp32' '-mno-relax' '-nostdlib' '-Wl,--no-relax' '-T' "$root/script/release_v442/split4k.ld" "-I$out" $source '-o' "$out/$case.elf"
  if ($LASTEXITCODE) { throw "$case compile failed" }
  & "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$out/$case.elf" "$out/$case.bin"
  if ($LASTEXITCODE) { throw 'objcopy failed' }
  & python -B "$root/script/harvard/prepare_split4k.py" "$out/$case.bin" "$out/$case"
  if ($LASTEXITCODE) { throw 'Image preparation failed' }
  Copy-Item "$RtlDirectory/*.bin" "$out/$case" -Force
}
$sim = if ($SimulationDirectory) { "$SimulationDirectory/obj/Vbenchmark_ram_tb.exe" } else { "$root/build/v46_bench_sim/obj/Vbenchmark_ram_tb.exe" }
if (!(Test-Path $sim)) { throw 'Run test_benchmarks.ps1 to build the RTL simulator first' }
foreach ($case in @('mulshift', 'exhaustive')) {
  Push-Location "$out/$case"
  try {
    & $sim +DIRECTED *> simulation.log
    if ($LASTEXITCODE -or !(Select-String simulation.log -Pattern 'PASS benchmark cycles=' -Quiet)) { throw "$case simulation failed" }
    Write-Output "$case passed"
  } finally { Pop-Location }
}
