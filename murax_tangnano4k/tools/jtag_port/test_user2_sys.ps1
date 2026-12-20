param([string]$RtlDirectory = 'build/v43_user2_sys_soc/generated', [switch]$V442Map, [switch]$CompactPc)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$rtlDir = (Resolve-Path $RtlDirectory).Path
$out = Join-Path $root $(if ($V442Map) { 'build/v442_user2_validation' } else { 'build/v43_user2_validation' })
New-Item -ItemType Directory -Force $out | Out-Null
. C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1
Get-ChildItem $rtlDir -Filter '*.bin' -File | Copy-Item -Destination $out -Force
Push-Location $out
try {
    $map = if ($V442Map) { '1' } else { '0' }
    $compact = if ($V442Map -or $CompactPc) { '1' } else { '0' }
    & iverilog -g2012 -s jtag_user1_word_loader_sync_tb '-Pjtag_user1_word_loader_sync_tb.USER2_SYS_SYNC=1' "-Pjtag_user1_word_loader_sync_tb.V442_MAP=$map" "-Pjtag_user1_word_loader_sync_tb.COMPACT_PC=$compact" -o test.vvp `
        "C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/simlib/gw1n/prim_sim.v" "$rtlDir/MuraxJtag.v" "$root/src/jtag/jtag_user1_word_loader_ram.v" `
        "$root/src/jtag/jtag_user1_word_loader_sync_ip.v" "$root/tests/jtag/murax_jtag_sync_tb.v" *> compile.log
    if ($LASTEXITCODE) { throw "Compilation failed, see $out/compile.log" }
    & vvp test.vvp *> run.log
    if ($LASTEXITCODE -or !(Select-String run.log -Pattern 'PASS jtag_user1_word_loader_sync_tb' -Quiet)) {
        throw "Simulation failed, see $out/run.log"
    }
    Get-Content run.log -Tail 5
} finally { Pop-Location }
