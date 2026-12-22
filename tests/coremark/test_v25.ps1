param(
    [int]$Iterations = 1,
    [switch]$Relax = $true,
    [switch]$Waveform,
    [ValidateSet('performance', 'validation', 'both')][string]$Mode = 'performance'
)
$ErrorActionPreference = 'Stop'
$waveArgs = if ($Waveform) { @('+WAVEFORM') } else { @() }
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$rtl = Join-Path $root 'build/v25_soc/generated'
$variant = if ($Relax) { 'o2-lto-relax' } else { 'o2-lto' }
$out = Join-Path $root "build/coremark/$variant/trim-main/run-$Iterations"
if (!(Test-Path (Join-Path $rtl 'MuraxJtag.v'))) { throw 'Build V2.5 RTL first' }
& (Join-Path $PSScriptRoot 'build.ps1') -Iterations $Iterations -Relax:$Relax
if ($LASTEXITCODE) { throw 'CoreMark build failed' }
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
$spModel = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$sim = Join-Path $out 'simulation'
New-Item -ItemType Directory -Force $sim | Out-Null
& iverilog '-g2012' '-s' 'coremark_v25_tb' '-o' "$sim/coremark.vvp" "$rtl/MuraxJtag.v" $spModel (Join-Path $PSScriptRoot 'coremark_v25_tb.v')
if ($LASTEXITCODE) { throw 'CoreMark simulation compile failed' }
$modes = if ($Mode -eq 'both') { @('performance', 'validation') } else { @($Mode) }
foreach ($mode in $modes) {
    $dir = Join-Path $sim $mode
    New-Item -ItemType Directory -Force $dir | Out-Null
    Get-ChildItem $rtl -Filter '*.bin' -File | Copy-Item -Destination $dir -Force
    & python -B (Join-Path $root 'script/harvard/prepare_split4k.py') "$out/$mode.bin" $dir
    if ($LASTEXITCODE) { throw 'CoreMark image preparation failed' }
    Push-Location $dir
    try {
        $result = & vvp '../coremark.vvp' @waveArgs 2>&1
        $result | Set-Content 'simulation.log'
        $result
        if ($LASTEXITCODE -or !($result -match 'PASS CoreMark CRC cycles=') -or ($result -match 'ERROR:')) {
            throw "CoreMark $mode simulation failed"
        }
    } finally { Pop-Location }
}
