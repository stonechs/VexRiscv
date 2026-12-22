param([switch]$V21)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$suite = 'C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1'
if (Test-Path -LiteralPath $suite) { . $suite }
$iverilog = (Get-Command iverilog -ErrorAction Stop).Source
$vvp = (Get-Command vvp -ErrorAction Stop).Source
$out = if ($V21) { Join-Path $root 'build/jtag_v21_final_no_uart' } else { Join-Path $root 'build/jtag_two_stage_no_injector_sync_no_uart' }
Push-Location $out
try {
    & $iverilog '-g2012' '-s' 'jtag_user1_word_loader_sync_tb' '-o' 'sim.vvp' `
        'generated/MuraxJtag.v' "$root/src/jtag/jtag_user1_word_loader_ram.v" `
        "$root/src/jtag/jtag_user1_word_loader_sync_ip.v" "$root/tests/jtag/murax_jtag_sync_tb.v"
    if ($LASTEXITCODE -ne 0) { throw 'Simulation compilation failed' }
    & $vvp 'sim.vvp' 2>&1 | Tee-Object -FilePath 'sim.log'
    if ($LASTEXITCODE -ne 0 -or !(Select-String -Path 'sim.log' -Pattern 'PASS jtag_user1_word_loader_sync_tb' -Quiet)) {
        throw 'Simulation failed'
    }
    $env:PYTHONDONTWRITEBYTECODE = '1'
    & python "$root/tests/jtag/test_host.py"
    if ($LASTEXITCODE -ne 0) { throw 'Host tests failed' }
    if ($V21) {
        & $iverilog '-g2012' '-s' 'alu_tb' '-o' 'v21_alu.vvp' `
            'generated/MuraxJtag.v' "$root/tests/jtag/v21_alu_tb.v"
        if ($LASTEXITCODE -ne 0) { throw 'V2.1 ALU test compilation failed' }
        & $vvp 'v21_alu.vvp' 2>&1 | Tee-Object -FilePath 'v21_alu.log'
        if ($LASTEXITCODE -ne 0 -or !(Select-String -Path 'v21_alu.log' -Pattern 'PASS 10000 randomized arithmetic vectors' -Quiet)) {
            throw 'V2.1 ALU test failed'
        }
    }
} finally { Pop-Location }
