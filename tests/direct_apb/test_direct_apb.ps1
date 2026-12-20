param([string]$Rtl = '', [string]$Suite = 'C:/Users/maco/AppData/Local/oss-cad-suite')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
if (!$Rtl) { $Rtl = Join-Path $root 'build/v451_soc/generated/MuraxJtag.v' }
$out = Join-Path $root 'build/direct-apb-test'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$previousPath = $env:PATH
try {
    $env:PATH = "$Suite/bin;$Suite/lib;C:/Program Files/Git/usr/bin;$previousPath"
    & "$Suite/bin/iverilog.exe" -g2012 -s tb -o "$out/test.vvp" $Rtl "$PSScriptRoot/tb.v"
    if ($LASTEXITCODE) { throw 'Direct APB compile failed' }
    & "$Suite/bin/vvp.exe" "$out/test.vvp"
    if ($LASTEXITCODE) { throw 'Direct APB test failed' }
} finally { $env:PATH = $previousPath }