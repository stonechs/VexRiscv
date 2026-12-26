param([string]$OutputDirectory = '', [switch]$GpRelax, [switch]$V26, [switch]$V23, [switch]$V24, [int]$Iterations = 50000, [switch]$Rv32im, [switch]$Relax, [switch]$O3, [switch]$NoInline, [Alias('V22')][switch]$Optimized, [switch]$AllowInline, [switch]$ByteStrings, [switch]$TimerCount, [switch]$RamResult, [switch]$Rv32e)
$ErrorActionPreference = 'Stop'
if ($V26) {
    if ($V23 -or $V24 -or $Rv32im -or $Relax -or $O3 -or $NoInline -or $Optimized -or $AllowInline -or $ByteStrings) { throw 'V26 uses a fixed compiler preset' }
    $V24 = $true
}
if ($V24) {
    if ($V23 -or $Optimized -or $Rv32im -or $Relax -or $O3 -or $NoInline -or $AllowInline -or $ByteStrings) { throw 'V24 uses a fixed compiler preset' }
    $Optimized = $true
}
if ($V23) {
    if ($Optimized -or $Rv32im -or $Relax -or $O3 -or $NoInline -or $AllowInline -or $ByteStrings) { throw 'V23 uses the fixed V2.2 compiler preset' }
    $Optimized = $true
}
if ($AllowInline -and !$Optimized) { throw 'AllowInline requires Optimized' }
if ($ByteStrings -and !$Optimized) { throw 'ByteStrings requires Optimized' }
if ($Optimized) {
    if ($Rv32im -or $Relax -or $O3 -or $NoInline) { throw 'Optimized cannot be combined with compiler options' }
    $Relax = $O3 = $true
    $NoInline = !$AllowInline
}
if ($Iterations -lt 1 -or $Iterations -gt 50000) { throw 'Iterations must be 1..50000' }
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$bin = 'D:/toolsBig/riscv/xpack-riscv-none-elf-gcc-15.2.0-1/bin'
$gcc = Join-Path $bin 'riscv-none-elf-gcc.exe'
$objcopy = Join-Path $bin 'riscv-none-elf-objcopy.exe'
$size = Join-Path $bin 'riscv-none-elf-size.exe'
foreach ($tool in @($gcc, $objcopy, $size)) {
    if (!(Test-Path -LiteralPath $tool)) { throw "Missing $tool" }
}
$variant = if ($V26) { "zmmul/run-$Iterations" } elseif ($Rv32im) { "rv32im/run-$Iterations" } else { "run-$Iterations" }
if ($Optimized -and !$ByteStrings) { $variant = "word/$variant" }
if ($ByteStrings) { $variant = "byte/$variant" }
if ($NoInline) { $variant = "noinline/$variant" }
if ($O3) { $variant = "o3/$variant" }
if ($Relax) { $variant = "relax/$variant" }
if ($Rv32e -and !$V26) { throw 'Rv32e requires the V26 preset' }
$abi = if ($Rv32e) { 'ilp32e' } else { 'ilp32' }
$march = if ($Rv32e) { 'rv32e_zmmul' } elseif ($V26) { 'rv32i_zmmul' } elseif ($Rv32im) { 'rv32im' } else { 'rv32i' }
if ($Rv32e) { $variant = "rv32e/$variant" }
if ($V23) { $variant = "split4k/$variant" }
if ($V24) { $variant = "split4k/selectbuiltin/$variant" }
if ($GpRelax -and !$Relax) { throw "GpRelax requires Relax" }
if ($GpRelax) { $variant = "gp/$variant" }
$out = if ($OutputDirectory) { $OutputDirectory } else { Join-Path $root "build/v442_dhrystone/$variant" }
New-Item -ItemType Directory -Force -Path $out | Out-Null
$elf = Join-Path $out 'dhrystone.elf'
$binary = Join-Path $out 'dhrystone.bin'
$relaxCompile = if ($Relax) { '-mrelax' } else { '-mno-relax' }
$relaxLink = if ($GpRelax) { '--relax,--relax-gp' } elseif ($Relax) { '--relax,--no-relax-gp' } else { '--no-relax' }
$optimization = if ($O3) { @('-O3') } else { @('-O2', '-fno-inline') }
if ($O3 -and $NoInline) { $optimization = @($optimization) + @('-fno-inline') }
if ($RamResult -and !$GpRelax) { throw 'RamResult requires GpRelax' }
$linkScript = if ($RamResult) { "$root/script/release_v46/benchmark_gp.ld" } elseif ($GpRelax) { "$PSScriptRoot/dhrystone_gp.ld" } else { "$PSScriptRoot/split4k.ld" }
$flags = @('-std=gnu89') + $optimization + @('-fno-builtin',
    '-fno-tree-loop-distribute-patterns', '-ffreestanding', "-march=$march",
    "-mabi=$abi", '-msmall-data-limit=0', $relaxCompile,
    '-nostdlib', '-nostartfiles', '-DTIME', "-DDHRY_ITERS=$Iterations",
    "-Wl,$relaxLink,-Map,$out/dhrystone.map", '-T', $linkScript)
$start = if ($GpRelax) { "$root/tests/benchmarks/sources/dhrystone/start_gp.S" } else { "$root/tests/benchmarks/sources/dhrystone/start.S" }
if ($Optimized -and !$ByteStrings) { $flags += '-DDHRY_WORD_STRINGS' }
if ($env:VEX_SINGLE_TIMER -eq '1') { $flags += '-DBENCH_SINGLE_TIMER=1' }
if ($env:VEX_SIMPLE_TIMER -eq '1') { $flags += '-DBENCH_SIMPLE_TIMER=1' }
if ($TimerCount) { $flags += '-DBENCH_TIMER_COUNT=1' }
if ($RamResult) {
    $flags += '-DBENCH_RAM_RESULT=1'
}
if ($V24) {
    foreach ($unit in @('dhry_1', 'dhry_2', 'runtime_fixed')) {
        $extra = if ($unit -ne 'runtime_fixed') { @('-Dstrcpy=__builtin_strcpy', '-Dstrcmp=__builtin_strcmp') } else { @() }
        & $gcc @flags @extra '-c' (Join-Path (Join-Path $root 'tests/benchmarks/sources/dhrystone') "$unit.c") '-o' (Join-Path $out "$unit.o")
        if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $unit" }
    }
    & $gcc @flags $start (Join-Path $out 'dhry_1.o') (Join-Path $out 'dhry_2.o') (Join-Path $out 'runtime_fixed.o') '-lgcc' '-o' $elf
} else {
    & $gcc @flags $start (Join-Path (Join-Path $root 'tests/benchmarks/sources/dhrystone') 'dhry_1.c') (Join-Path (Join-Path $root 'tests/benchmarks/sources/dhrystone') 'dhry_2.c') (Join-Path (Join-Path $root 'tests/benchmarks/sources/dhrystone') 'runtime_fixed.c') '-lgcc' '-o' $elf
}
if ($LASTEXITCODE -ne 0) { throw 'Compilation failed' }
& $objcopy '-O' 'binary' $elf $binary
if ($LASTEXITCODE -ne 0) { throw 'objcopy failed' }
& $size $elf
if ($LASTEXITCODE -ne 0) { throw 'size failed' }
Write-Output "Image: $binary ($((Get-Item -LiteralPath $binary).Length) bytes), iterations: $Iterations"
