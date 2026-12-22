param(
    [switch]$SkipFirmwareBuild,
    [switch]$Baseline,
    [switch]$OriginalMain,
    [switch]$GpRelax,
    [switch]$NoUnroll,
    [ValidateSet('O2','O3','Os','Oz')][string]$Optimization = 'O3',
    [string]$SuiteRoot = 'C:/Users/maco/AppData/Local/oss-cad-suite'
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path.Replace('\', '/')
$kind = if ($Baseline) { "baseline" } else { "experiment" }
$rtl = if ($Baseline) { "$root/build/v293_soc/generated" } else { "$root/build/exp_static_load_soc/generated" }
$out = if ($OriginalMain) { "$root/build/v293_coremark_clang" } else { "$root/build/v293_coremark_clang_compact" }
if ($Optimization -ne 'Os') { $out = "${out}_$($Optimization.ToLowerInvariant())" }
if ($GpRelax) { $out = "${out}_gp" }
if ($NoUnroll) { $out = "${out}_nounroll" }
$sim = "$out/simulation-verilator-ipc-$kind"
$obj = "$sim/obj-cxx17"
$verilator = "$SuiteRoot/bin/verilator_bin.exe"
$prim = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
foreach ($file in @($verilator, $prim, "$rtl/MuraxJtag.v")) {
    if (!(Test-Path -LiteralPath $file)) { throw "Missing $file" }
}
if (!$SkipFirmwareBuild) {
    & "$PSScriptRoot/../release_v293/build_coremark_clang.ps1" -OriginalMain:$OriginalMain -GpRelax:$GpRelax -NoUnroll:$NoUnroll -Optimization $Optimization
    if ($LASTEXITCODE) { throw 'CoreMark build failed' }
}
if (!(Test-Path -LiteralPath "$out/coremark.bin")) { throw 'Missing coremark.bin' }

# GNU Make needs sh on Windows. GCC 16.2 with the default C++ dialect
# fails to link std::string move constructors; use C++17 for all objects.
$oldPath = $env:PATH
$oldVerilatorRoot = $env:VERILATOR_ROOT
try {
    $gitSh = 'C:/Program Files/Git/usr/bin'
    if (Test-Path -LiteralPath "$gitSh/sh.exe") { $env:PATH = "$gitSh;$env:PATH" }
    $env:PATH = "$SuiteRoot/bin;$SuiteRoot/lib;$env:PATH"
    $env:VERILATOR_ROOT = "$SuiteRoot/share/verilator"
    $make = (Get-Command make.exe -ErrorAction Stop).Source
    $null = Get-Command g++.exe -ErrorAction Stop
    New-Item -ItemType Directory -Force $sim | Out-Null
    Get-ChildItem $rtl -Filter '*.bin' -File | Copy-Item -Destination $sim -Force
    & python -B "$root/script/harvard/prepare_split4k.py" "$out/coremark.bin" $sim
    if ($LASTEXITCODE) { throw 'Image preparation failed' }
    & $verilator '--cc' '--timing' '--main' '--exe' '--Mdir' $obj '--top-module' 'coremark_v25_tb' '-Wno-fatal' "$rtl/MuraxJtag.v" $prim "$PSScriptRoot/coremark_ipc_tb.v" *> "$sim/verilate-cxx17.log"
    if ($LASTEXITCODE) { throw "Verilator generation failed, see $sim/verilate-cxx17.log" }
    & $make '-C' $obj '-f' 'Vcoremark_v25_tb.mk' '-j4' 'USER_CPPFLAGS=-std=gnu++17' *> "$sim/compile-cxx17-script.log"
    if ($LASTEXITCODE) { throw "Verilator C++ build failed, see $sim/compile-cxx17-script.log" }
    Push-Location $sim
    try {
        $result = & './obj-cxx17/Vcoremark_v25_tb.exe' 2>&1
        $exitCode = $LASTEXITCODE
        $result | Set-Content 'simulation-cxx17.log'
        $result
        if ($exitCode -or !($result -match 'PASS CoreMark CRC cycles=')) { throw 'Verilator CoreMark simulation failed' }
    } finally { Pop-Location }
} finally {
    $env:PATH = $oldPath
    $env:VERILATOR_ROOT = $oldVerilatorRoot
}
