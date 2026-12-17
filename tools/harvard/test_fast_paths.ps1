param([ValidateSet('0','1','2')][string]$RasDepth = '0', [ValidateSet('none','mask','split','retime')][string]$FetchValidStudy = 'none', [ValidateSet('none','flat','decision','combo')][string]$PcFeedbackStudy = 'none', [ValidateSet('none','hold','ready','compare','combo')][string]$TimingStudy = 'none', [ValidateSet('legacy','finalmux','onehot')][string]$LoadSelectStudy = 'legacy', [ValidateSet('none','branchguard','lwonly','both')][string]$LoadBypassStudy = 'none', [ValidateSet('Address','Operands','Both')][string]$Variant = 'Both', [switch]$Generate,
      [ValidateSet('none','jal','target','redirect','static','jalr','targetstatic')][string]$BranchStudy = 'none')
$ErrorActionPreference = 'Stop'
if (!$PSBoundParameters.ContainsKey('LoadSelectStudy') -and $LoadBypassStudy -eq 'both') {
    $LoadSelectStudy = 'finalmux'
}
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$suite = 'C:/Users/maco/AppData/Local/oss-cad-suite/environment.ps1'
if (Test-Path -LiteralPath $suite) { . $suite }
$iverilog = (Get-Command iverilog -ErrorAction Stop).Source
$vvp = (Get-Command vvp -ErrorAction Stop).Source
$suffix = switch ($Variant) { 'Address' { 'addr' } 'Operands' { 'sel' } 'Both' { 'addr_sel' } }
if ($Generate) {
    & (Join-Path $root 'tools/jtag_port/build.ps1') -Harvard -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable `
        -FastAddress:($Variant -ne 'Operands') -FastOperands:($Variant -ne 'Address') -BranchStudy $BranchStudy -LoadBypassStudy $LoadBypassStudy -LoadSelectStudy $LoadSelectStudy -TimingStudy $TimingStudy -PcFeedbackStudy $PcFeedbackStudy -FetchValidStudy $FetchValidStudy -RasDepth $RasDepth -GenerateOnly
}
if ($BranchStudy -ne 'none') { $suffix += "_study_$BranchStudy" }
if ($LoadBypassStudy -ne "none") { $suffix += "_load_$LoadBypassStudy" }
if ($LoadSelectStudy -ne "legacy") { $suffix += "_select_$LoadSelectStudy" }
if ($TimingStudy -ne "none") { $suffix += "_timing_$TimingStudy" }
if ($PcFeedbackStudy -ne "none") { $suffix += "_pc_$PcFeedbackStudy" }
if ($FetchValidStudy -ne "none") { $suffix += "_valid_$FetchValidStudy" }
if ($RasDepth -ne "0") { $suffix += "_ras_$RasDepth" }
$generated = Join-Path $root "build/jtag_harvard_three_stage_alu_fast_${suffix}_no_uart/generated"
$out = Join-Path $root "build/test_fast_${suffix}"
New-Item -ItemType Directory -Force -Path $out | Out-Null
Copy-Item -LiteralPath (Join-Path $generated 'MuraxJtag.v') -Destination $out -Force
Get-ChildItem -LiteralPath $generated -Filter '*.bin' -File | Copy-Item -Destination $out -Force
& (Join-Path $root 'tests/dhrystone/build.ps1') -Iterations 100
& python -B (Join-Path $root 'tools/harvard/prepare_lanes.py') (Join-Path $root 'build/dhrystone/run-100/dhrystone.bin') $out
if ($LASTEXITCODE -ne 0) { throw 'Lane preparation failed' }
Push-Location $out
try {
    & $iverilog '-g2012' '-s' 'harvard_dhrystone_tb' '-DHARVARD' '-o' 'dh.vvp' 'MuraxJtag.v' "$root/tests/harvard/dhrystone_tb.v"
    if ($LASTEXITCODE -ne 0) { throw 'Dhrystone compilation failed' }
    & $vvp 'dh.vvp' 2>&1 | Tee-Object -FilePath 'dh.log'
    if ($LASTEXITCODE -ne 0 -or !(Select-String -Path 'dh.log' -Pattern 'PASS Dhrystone cycles=' -Quiet)) { throw 'Dhrystone failed' }
    & $iverilog '-g2012' '-s' 'jtag_user1_word_loader_sync_tb' '-o' 'jt.vvp' 'MuraxJtag.v' `
        "$root/src/jtag/jtag_user1_word_loader_ram.v" "$root/src/jtag/jtag_user1_word_loader_sync_ip.v" "$root/tests/jtag/murax_jtag_sync_tb.v"
    if ($LASTEXITCODE -ne 0) { throw 'JTAG compilation failed' }
    & $vvp 'jt.vvp' 2>&1 | Tee-Object -FilePath 'jt.log'
    if ($LASTEXITCODE -ne 0 -or !(Select-String -Path 'jt.log' -Pattern 'PASS jtag_user1_word_loader_sync_tb' -Quiet)) { throw 'JTAG simulation failed' }
    if ($Variant -ne 'Operands') {
        & $iverilog '-g2012' '-s' 'address_gen_tb' '-o' 'addr.vvp' 'MuraxJtag.v' "$root/tests/harvard/address_gen_tb.v"
        if ($LASTEXITCODE -ne 0) { throw 'Address test compilation failed' }
        & $vvp 'addr.vvp'
        if ($LASTEXITCODE -ne 0) { throw 'Address test failed' }
    }
    if ($RasDepth -ne '0') {
        & $iverilog '-g2012' '-s' 'harvard_dhrystone_tb' '-DHARVARD' '-o' 'ras_recovery.vvp' 'MuraxJtag.v' "$root/tests/harvard/ras_recovery_tb.v"
        if ($LASTEXITCODE -ne 0) { throw 'RAS recovery compilation failed' }
        & $vvp 'ras_recovery.vvp'
        if ($LASTEXITCODE -ne 0) { throw 'RAS recovery failed' }
    }
    if ($FetchValidStudy -ne 'none') {
        & $iverilog '-g2012' '-s' 'fetch_valid_tb' '-o' 'fetch_valid.vvp' 'MuraxJtag.v' "$root/tests/harvard/fetch_valid_tb.v"
        if ($LASTEXITCODE -ne 0) { throw 'Fetch validity compilation failed' }
        & $vvp 'fetch_valid.vvp'
        if ($LASTEXITCODE -ne 0) { throw 'Fetch validity failed' }
    }
    if ($PcFeedbackStudy -in @('flat','combo')) {
        & $iverilog '-g2012' '-s' 'pc_select_tb' '-o' 'pc.vvp' 'MuraxJtag.v' "$root/tests/harvard/pc_select_tb.v"
        if ($LASTEXITCODE -ne 0) { throw 'PC selection compilation failed' }
        & $vvp 'pc.vvp'
        if ($LASTEXITCODE -ne 0) { throw 'PC selection failed' }
    }
    if ($TimingStudy -in @('compare','combo') -or $PcFeedbackStudy -in @('decision','combo')) {
        & $iverilog '-g2012' '-s' 'branch_compare_tb' '-o' 'branch.vvp' 'MuraxJtag.v' "$root/tests/harvard/branch_compare_tb.v"
        if ($LASTEXITCODE -ne 0) { throw 'Branch comparison compilation failed' }
        & $vvp 'branch.vvp'
        if ($LASTEXITCODE -ne 0) { throw 'Branch comparison failed' }
    }
    if ($TimingStudy -in @('hold','combo')) {
        $wrapper = Join-Path (Split-Path $generated -Parent) 'murax_tangnano4k_jtag.v'
        & $iverilog '-g2012' '-s' 'loader_grant_tb' '-o' 'grant.vvp' 'MuraxJtag.v' $wrapper `
            "$root/src/jtag/jtag_user1_word_loader_sync_ip.v" "$root/src/jtag/jtag_user1_word_loader_ram.v" "$root/tests/harvard/loader_grant_tb.v"
        if ($LASTEXITCODE -ne 0) { throw 'Loader grant compilation failed' }
        & $vvp 'grant.vvp'
        if ($LASTEXITCODE -ne 0) { throw 'Loader grant failed' }
    }
    $env:PYTHONDONTWRITEBYTECODE = '1'
    & python "$root/tests/jtag/test_host.py"
    if ($LASTEXITCODE -ne 0) { throw 'Host tests failed' }
} finally { Pop-Location }
