param([switch]$SkipGenerate, [switch]$FetchModes, [switch]$ThreeStage, [switch]$TimingVariants)
$ErrorActionPreference = 'Stop'
if ($TimingVariants -and !$ThreeStage) { throw 'TimingVariants requires -ThreeStage' }
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$suite = 'C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1'
if (Test-Path -LiteralPath $suite) { . $suite }
$iverilog = (Get-Command iverilog -ErrorAction Stop).Source
$vvp = (Get-Command vvp -ErrorAction Stop).Source
if (!$SkipGenerate) {
    & (Join-Path $root 'script/jtag_port/build.ps1') -V21 -GenerateOnly
    & (Join-Path $root 'script/jtag_port/build.ps1') -Harvard -GenerateOnly
    if ($ThreeStage) {
        & (Join-Path $root 'script/jtag_port/build.ps1') -Harvard -ThreeStage -GenerateOnly
    }
    if ($TimingVariants) {
        $build = Join-Path $root 'script/jtag_port/build.ps1'
        & $build -Harvard -ThreeStage -NoMemoryBypass -GenerateOnly
        & $build -Harvard -ThreeStage -AluOnlyMemoryBypass -GenerateOnly
        & $build -Harvard -ThreeStage -FastFetchEnable -GenerateOnly
        & $build -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable -GenerateOnly
    }
    if ($FetchModes) {
        foreach ($mode in @('injector', 'fork', 'buffer', 'decoupled', 'early')) {
            & (Join-Path $root 'script/jtag_port/build.ps1') -Harvard -FetchMode $mode -GenerateOnly
        }
    }
}
& (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 100
$image = Join-Path $root 'build/dhrystone/run-100/dhrystone.bin'
$results = @{}
$variants = @('jtag_v21_final_no_uart', 'jtag_harvard_no_uart')
if ($ThreeStage) { $variants += 'jtag_harvard_three_stage_no_uart' }
if ($TimingVariants) {
    $variants += @('jtag_harvard_three_stage_nomb_no_uart', 'jtag_harvard_three_stage_alu_no_uart',
        'jtag_harvard_three_stage_fast_no_uart', 'jtag_harvard_three_stage_alu_fast_no_uart')
}
if ($FetchModes) {
    $variants += @('injector', 'fork', 'buffer', 'decoupled', 'early') | ForEach-Object { "jtag_harvard_${_}_no_uart" }
}
foreach ($variant in $variants) {
    $generated = Join-Path $root "build/$variant/generated"
    $out = Join-Path $root "build/harvard_compare/$variant"
    New-Item -ItemType Directory -Force -Path $out | Out-Null
    Copy-Item -LiteralPath (Join-Path $generated 'MuraxJtag.v') -Destination $out -Force
    Get-ChildItem -LiteralPath $generated -Filter '*.bin' -File | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $out -Force
    }
    & python -B (Join-Path $PSScriptRoot 'prepare_lanes.py') $image $out
    if ($LASTEXITCODE -ne 0) { throw 'Lane preparation failed' }
    Push-Location $out
    try {
        $defines = @()
        if ($variant -like 'jtag_harvard*') { $defines += '-DHARVARD' }
        & $iverilog '-g2012' '-s' 'harvard_dhrystone_tb' @defines '-o' 'sim.vvp' `
            'MuraxJtag.v' "$root/tests/harvard/dhrystone_tb.v"
        if ($LASTEXITCODE -ne 0) { throw "Compilation failed for $variant" }
        $log = & $vvp 'sim.vvp' 2>&1 | Tee-Object -FilePath 'sim.log' | Out-String
        if ($LASTEXITCODE -ne 0 -or $log -notmatch 'PASS Dhrystone cycles=(\d+)') {
            throw "Simulation failed for $variant : $log"
        }
        $results[$variant] = [long]$Matches[1]
        Write-Output "$variant : $log"
    } finally { Pop-Location }
}
$base = $results['jtag_v21_final_no_uart']
$split = $results['jtag_harvard_no_uart']
Write-Output "Cycles: shared=$base split=$split"
Write-Output ("Throughput change at equal clock: {0:F2}%" -f (($base / $split - 1) * 100))
if ($ThreeStage) {
    $three = $results['jtag_harvard_three_stage_no_uart']
    Write-Output ("Three-stage vs two-stage throughput change: {0:F2}%" -f (($split / $three - 1) * 100))
}
