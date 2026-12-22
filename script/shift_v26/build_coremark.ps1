param([string]$CoreMarkRoot = '')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$CoreMarkRoot) { $CoreMarkRoot = Join-Path $root 'third_party/coremark' }
$port = Join-Path $root 'script/release_v28/coremark'
$bin = 'C:/Users/maco/AppData/Roaming/xPacks/riscv-none-elf-gcc/xpack-riscv-none-elf-gcc-15.2.0-1/bin'
$out = Join-Path $root 'build/v26_shift2_coremark'
New-Item -ItemType Directory -Force $out | Out-Null
& python -B "$port/prepare_main.py" "$CoreMarkRoot/core_main.c" "$out/core_main.c"
if ($LASTEXITCODE) { throw 'CoreMark preparation failed' }
$flags = @('-O2','-flto','-std=gnu99','-march=rv32i_zmmul','-mabi=ilp32','-mrelax',
    '-msmall-data-limit=0','-ffreestanding','-fno-builtin','-fno-common',
    '-ffunction-sections','-fdata-sections','-nostdlib','-nostartfiles',
    '-DHAS_FLOAT=0','-DHAS_C99=0','-DHAS_TIME_H=0','-DUSE_CLOCK=0',
    '-DMEM_METHOD=MEM_STATIC','-DMAIN_HAS_NOARGC=1','-DPERFORMANCE_RUN=1',
    '-DITERATIONS=1','-DCPU_HZ=27000000u','-I',$port,'-I',$CoreMarkRoot,
    '-Wl,--relax,--no-relax-gp,--gc-sections','-T',"$root/tests/dhrystone/split4k.ld")
& "$bin/riscv-none-elf-gcc.exe" @flags "$port/start.S" "$out/core_main.c" `
    "$CoreMarkRoot/core_list_join.c" "$CoreMarkRoot/core_matrix.c" `
    "$CoreMarkRoot/core_state.c" "$CoreMarkRoot/core_util.c" "$port/core_portme.c" '-lgcc' '-o' "$out/coremark.elf"
if ($LASTEXITCODE) { throw 'CoreMark link failed' }
& "$bin/riscv-none-elf-objcopy.exe" '-O' 'binary' "$out/coremark.elf" "$out/coremark.bin"
if ($LASTEXITCODE) { throw 'CoreMark objcopy failed' }
& python -B "$root/script/harvard/prepare_split4k.py" "$out/coremark.bin" "$out/lanes"
if ($LASTEXITCODE) { throw 'CoreMark image preparation failed' }
