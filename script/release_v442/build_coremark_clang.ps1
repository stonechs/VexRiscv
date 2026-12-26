param(
    [string]$OutputDirectory = '',
    [string]$CoreMarkRoot = '',
    [switch]$OriginalMain,
    [switch]$GpRelax,
    [switch]$NoUnroll,
    [switch]$TimerCount,
    [switch]$RamResult,
    [ValidateSet('O2','O3','Os','Oz')][string]$Optimization = 'O3',
    [string]$Llvm = 'D:/toolsBig/llvm/clang+llvm-21.1.8-x86_64-pc-windows-msvc/bin',
    [string]$RiscvBin = 'D:/toolsBig/riscv/xpack-riscv-none-elf-gcc-15.2.0-1/bin',
    [switch]$Rv32e,
    [switch]$CompactMatrixInit
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$CoreMarkRoot) { $CoreMarkRoot = Join-Path $root 'tests/benchmarks/sources/coremark/upstream' }
$port = Join-Path $root 'tests/benchmarks/sources/coremark'
$out = Join-Path $root $(if ($OriginalMain) { 'build/v442_coremark_clang' } else { 'build/v442_coremark_clang_compact' })
if ($Optimization -ne 'Os') { $out = "${out}_$($Optimization.ToLowerInvariant())" }
if ($GpRelax) { $out = "${out}_gp" }
if ($NoUnroll) { $out = "${out}_nounroll" }
if ($Rv32e) { $out += '_rv32e' }
if ($CompactMatrixInit) { $out += '_compact_init' }
if ($OutputDirectory) { $out = $OutputDirectory }
New-Item -ItemType Directory -Force $out | Out-Null
$linker = & "$root/script/resolve_ld_lld.ps1" -ProjectRoot $root
$isa = if ($Rv32e) { '-march=rv32e_zmmul','-mabi=ilp32e' } else { '-march=rv32i_zmmul','-mabi=ilp32' }
$libgcc = (& "$RiscvBin/riscv-none-elf-gcc.exe" @isa '-print-libgcc-file-name').Trim()
if ($LASTEXITCODE -or !(Test-Path -LiteralPath $libgcc)) { throw 'RISC-V libgcc not found' }
$prepare = if ($OriginalMain) { "$port/prepare_main.py" } else { "$port/prepare_main_compact.py" }
& python -B $prepare "$CoreMarkRoot/core_main.c" "$out/core_main.c"
if ($LASTEXITCODE) { throw 'CoreMark preparation failed' }
$start = if ($GpRelax) { "$PSScriptRoot/coremark_start_gp.S" } else { "$port/start.S" }
$linkScript = if ($GpRelax) { "$PSScriptRoot/coremark_gp.ld" } else { "$PSScriptRoot/split4k.ld" }
if ($RamResult) {
    if (!$GpRelax) { throw 'RamResult requires GpRelax' }
    $linkScript = "$root/script/release_v46/benchmark_gp.ld"
}
$relax = if ($GpRelax) { '-Wl,--relax-gp' } else { '-Wl,--no-relax-gp' }
$flags = @('--target=riscv32-unknown-elf',"-$Optimization",'-flto','-std=gnu99',
    $isa[0],$isa[1],'-mrelax','-msmall-data-limit=0',
    '-ffreestanding','-fno-builtin','-fno-common','-Wno-macro-redefined','-ffunction-sections','-fdata-sections',
    '-nostdlib',"-fuse-ld=$linker",'-DHAS_FLOAT=0','-DHAS_C99=0','-DHAS_TIME_H=0',
    '-DUSE_CLOCK=0','-DMEM_METHOD=MEM_STATIC','-DMAIN_HAS_NOARGC=1','-DPERFORMANCE_RUN=1',
    '-DITERATIONS=1','-DCPU_HZ=27000000u','-I',$port,'-I',$CoreMarkRoot,
    '-Wl,--relax,--gc-sections',$relax,"-Wl,-T,$linkScript")
if ($CompactMatrixInit) { $flags += '-DBENCH_COMPACT_MATRIX_INIT=1' }
if ($NoUnroll) { $flags += '-fno-unroll-loops' }
if ($env:VEX_SINGLE_TIMER -eq '1') { $flags += '-DBENCH_SINGLE_TIMER=1' }
if ($env:VEX_SIMPLE_TIMER -eq '1') { $flags += '-DBENCH_SIMPLE_TIMER=1' }
if ($TimerCount) { $flags += '-DBENCH_TIMER_COUNT=1' }
if ($RamResult) { $flags += '-DBENCH_RAM_RESULT=1' }
& "$Llvm/clang.exe" @flags $start "$out/core_main.c" `
    "$CoreMarkRoot/core_list_join.c" "$CoreMarkRoot/core_matrix.c" `
    "$CoreMarkRoot/core_state.c" "$CoreMarkRoot/core_util.c" "$port/core_portme.c" $libgcc '-o' "$out/coremark.elf"
if ($LASTEXITCODE) { throw 'Clang CoreMark link failed' }
& "$RiscvBin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$out/coremark.elf" "$out/coremark.bin"
if ($LASTEXITCODE) { throw 'CoreMark objcopy failed' }
& python -B "$root/script/harvard/prepare_split4k.py" "$out/coremark.bin" "$out/lanes"
if ($LASTEXITCODE) { throw 'CoreMark image preparation failed' }
