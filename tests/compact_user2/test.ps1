param()
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$out = Join-Path $root 'build/compact_user2_test'
New-Item -ItemType Directory -Force $out | Out-Null
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
Push-Location $root
try {
    & iverilog -g2012 -s compact_user2_tb -o "$out/test.vvp" src/jtag/jtag_user1_word_loader_ram.v src/jtag/jtag_user1_word_loader_sync_ip.v src/jtag/murax_tangnano4k_jtag_compact.v tests/compact_user2/compact_user2_tb.v
    if ($LASTEXITCODE) { throw 'RTL compilation failed' }
    & vvp "$out/test.vvp"
    if ($LASTEXITCODE) { throw 'RTL simulation failed' }
    & python -B tests/compact_user2/test_host.py
    if ($LASTEXITCODE) { throw 'Host tests failed' }
} finally { Pop-Location }
