param(
    [Parameter(Mandatory=$true)][string]$GeneratedDir,
    [Parameter(Mandatory=$true)][string]$LaneDir,
    [string]$OutputDir = 'build/bubble_profile'
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$generated = (Resolve-Path $GeneratedDir).Path
$lanes = (Resolve-Path $LaneDir).Path
$suite = 'C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1'
if (Test-Path $suite) { . $suite }
$iverilog = (Get-Command iverilog -ErrorAction Stop).Source
$vvp = (Get-Command vvp -ErrorAction Stop).Source
New-Item -ItemType Directory -Force $OutputDir | Out-Null
$out = (Resolve-Path $OutputDir).Path
Copy-Item (Join-Path $generated '*') $out -Force
Copy-Item (Join-Path $lanes 'lane*.hex') $out -Force
Push-Location $out
try {
    & $iverilog -g2012 -s bubble_profile_tb -o profile.vvp MuraxJtag.v "$root/tests/harvard/bubble_profile_tb.v"
    if ($LASTEXITCODE -ne 0) { throw 'Profile compilation failed' }
    & $vvp profile.vvp | Tee-Object profile.log
    if ($LASTEXITCODE -ne 0 -or !(Select-String profile.log -Pattern 'PROFILE cycles=' -Quiet)) { throw 'Profile simulation failed' }
    & python -B "$root/script/harvard/analyze_bubbles.py" bubbles.csv | Tee-Object analysis.txt
    if ($LASTEXITCODE -ne 0) { throw 'Profile analysis failed' }
} finally { Pop-Location }
