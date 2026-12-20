$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
& python -B "$PSScriptRoot/generate.py"
if ($LASTEXITCODE) { throw 'Router extraction failed' }
Push-Location "$root/build/v43_apb_equivalence"
try {
    & iverilog -g2012 -s apb_prdata_tb -o test.vvp routers.v tb.v *> compile.log
    if ($LASTEXITCODE) { throw 'Router compilation failed, see compile.log' }
    & vvp test.vvp *> run.log
    if ($LASTEXITCODE -or !(Select-String run.log -Pattern 'PASS APB router equivalence' -Quiet)) {
        throw 'Router equivalence failed, see run.log'
    }
    Get-Content run.log
} finally { Pop-Location }
