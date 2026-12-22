param([string]$Suite='C:/Users/maco/AppData/Local/oss-cad-suite')
$ErrorActionPreference='Stop'
$root=(Resolve-Path "$PSScriptRoot/../..").Path
$env:PATH="$Suite/bin;$Suite/lib;$env:PATH"
$prim='C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v'
$out="$root/build/ram-results-jtag.vvp"
& "$Suite/bin/iverilog.exe" -g2012 -s jtag_user1_word_loader_sync_tb `
    -P jtag_user1_word_loader_sync_tb.RAM_RESULTS=1 `
    -P jtag_user1_word_loader_sync_tb.USER2_SCAN_WIDTH=32 `
    -P jtag_user1_word_loader_sync_tb.USER2_SYS_SYNC=1 -o $out `
    "$root/build/v46_soc/generated/MuraxJtag.v" $prim `
    "$root/src/jtag/jtag_user1_word_loader_ram.v" `
    "$root/src/jtag/jtag_user1_word_loader_sync_ip.v" "$root/tests/jtag/murax_jtag_sync_tb.v"
if ($LASTEXITCODE) { throw 'USER1 test compilation failed' }
Push-Location "$root/build/v46_soc"
try {
    & "$Suite/bin/vvp.exe" $out *> ../ram-results-jtag.log
    if ($LASTEXITCODE -or !(Select-String ../ram-results-jtag.log -Pattern 'PASS USER1 CPU result RAM read after HOLD' -Quiet)) {
        throw 'USER1 result read test failed'
    }
    Write-Output 'PASS USER1 CPU result RAM read after HOLD'
} finally { Pop-Location }
