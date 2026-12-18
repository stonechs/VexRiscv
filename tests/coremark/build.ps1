param(
    [int]$Iterations = 1,
    [int]$CpuHz = 27000000,
    [switch]$Relax = $true,
    [string]$CoreMarkRoot = ''
)
$ErrorActionPreference = 'Stop'
if ($Iterations -lt 1 -or $CpuHz -lt 1) { throw 'Invalid iteration count or clock' }
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$CoreMarkRoot) { $CoreMarkRoot = Join-Path (Split-Path $root -Parent) 'coremark-rv32i' }
$CoreMarkRoot = (Resolve-Path $CoreMarkRoot).Path
$bin = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin'
$gcc = Join-Path $bin 'riscv-none-elf-gcc.exe'
$objcopy = Join-Path $bin 'riscv-none-elf-objcopy.exe'
$size = Join-Path $bin 'riscv-none-elf-size.exe'
foreach ($file in @($gcc, $objcopy, $size, (Join-Path $CoreMarkRoot 'core_main.c'))) {
    if (!(Test-Path -LiteralPath $file)) { throw "Missing $file" }
}
$variant = if ($Relax) { 'o2-lto-relax' } else { 'o2-lto' }
$out = Join-Path $root "build/coremark/$variant/trim-main/run-$Iterations"
New-Item -ItemType Directory -Force $out | Out-Null
& python -B (Join-Path $PSScriptRoot 'prepare_main.py') (Join-Path $CoreMarkRoot 'core_main.c') (Join-Path $out 'core_main.c')
if ($LASTEXITCODE) { throw 'CoreMark preparation failed' }
foreach ($mode in @('PERFORMANCE_RUN', 'VALIDATION_RUN')) {
    $name = if ($mode -eq 'PERFORMANCE_RUN') { 'performance' } else { 'validation' }
    $relaxCompile = if ($Relax) { '-mrelax' } else { '-mno-relax' }
    $relaxLink = if ($Relax) { '--relax,--no-relax-gp' } else { '--no-relax' }
    $flags = @('-O2', '-flto', '-std=gnu99', '-march=rv32i', '-mabi=ilp32', $relaxCompile,
        '-msmall-data-limit=0', '-ffreestanding', '-fno-builtin', '-fno-common',
        '-ffunction-sections', '-fdata-sections', '-nostdlib', '-nostartfiles',
        '-DHAS_FLOAT=0', '-DHAS_C99=0', '-DHAS_TIME_H=0', '-DUSE_CLOCK=0',
        '-DMEM_METHOD=MEM_STATIC', '-DMAIN_HAS_NOARGC=1', "-D$mode=1",
        "-DITERATIONS=$Iterations", "-DCPU_HZ=${CpuHz}u",
        '-I', $PSScriptRoot, '-I', $CoreMarkRoot,
        "-Wl,$relaxLink,--gc-sections,-Map,$out/$name.map",
        '-T', (Join-Path $root 'tests/dhrystone/split4k.ld'))
    $sources = @((Join-Path $PSScriptRoot 'start.S'), (Join-Path $out 'core_main.c'),
        (Join-Path $CoreMarkRoot 'core_list_join.c'), (Join-Path $CoreMarkRoot 'core_matrix.c'),
        (Join-Path $CoreMarkRoot 'core_state.c'), (Join-Path $CoreMarkRoot 'core_util.c'),
        (Join-Path $PSScriptRoot 'core_portme.c'))
    & $gcc @flags @sources '-lgcc' '-o' "$out/$name.elf"
    if ($LASTEXITCODE) { throw "CoreMark $name link failed" }
    & $objcopy '-O' 'binary' "$out/$name.elf" "$out/$name.bin"
    if ($LASTEXITCODE) { throw 'Binary conversion failed' }
    & $size "$out/$name.elf"
    if ($LASTEXITCODE) { throw 'Size failed' }
}
