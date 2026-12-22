param([switch]$V24, [switch]$V23, [ValidateSet('full','none','wb','load','alu')][string]$BypassStudy = 'full', [ValidateSet('none','load','jalr','pc','ras')][string]$TimingOpt = 'none', [ValidateSet('0','1','2')][string]$RasDepth = '0', [ValidateSet('none','mask','split','retime')][string]$FetchValidStudy = 'none', [ValidateSet('none','flat','decision','combo')][string]$PcFeedbackStudy = 'none', [ValidateSet('none','hold','ready','compare','combo')][string]$TimingStudy = 'none', [ValidateSet('legacy','finalmux','onehot','fullfinal')][string]$LoadSelectStudy = 'legacy', [ValidateSet('none','branchguard','lwonly','both')][string]$LoadBypassStudy = 'none', [switch]$GenerateOnly, [Alias('V22')][switch]$Optimized, [switch]$V21, [switch]$Harvard, [switch]$ThreeStage, [switch]$NoMemoryBypass, [switch]$AluOnlyMemoryBypass, [switch]$FastFetchEnable, [switch]$FastAddress, [switch]$FastOperands, [ValidateSet('none','jal','target','redirect','static','jalr','targetstatic')][string]$BranchStudy = 'none', [ValidateSet('default','injector','fork','buffer','decoupled','early')][string]$FetchMode = 'default', [switch]$Bypass, [switch]$TwoStage, [switch]$TwoStageBypass, [switch]$TwoStageBarrel, [switch]$TwoStageMulDiv, [switch]$DirectDBus, [switch]$TwoStageBypassDirect, [switch]$MuraxDefault, [switch]$TwoStageNoBypassDirect, [switch]$TwoStageNoInjector, [switch]$TwoStageAsyncInjector, [switch]$TwoStageNoInjectorSync, [switch]$TwoStageNoBypassNoInjectorSync)
$ErrorActionPreference = 'Stop'
$configurationArgs = @($PSBoundParameters.Keys | Where-Object { $_ -notin @('GenerateOnly', 'Optimized', 'BypassStudy', 'V23', 'V24') })
if ($Optimized -and $configurationArgs.Count) { throw 'Optimized cannot be combined with other configuration options' }
if (!$PSBoundParameters.Count -or ($PSBoundParameters.Count -eq 1 -and $GenerateOnly)) { $V24 = $true }
if ($V24 -and $V23) { throw 'Choose V23 or V24' }
if ($V23 -or $V24) {
    if ($configurationArgs.Count -or $Optimized -or $PSBoundParameters.ContainsKey('BypassStudy')) { throw 'V23/V24 cannot be combined with other configuration options' }
    $BypassStudy = 'alu'
    $Optimized = $true
}
if ($Optimized -or !$configurationArgs.Count) {
    $Optimized = $true
    $Harvard = $ThreeStage = $AluOnlyMemoryBypass = $FastFetchEnable = $FastAddress = $FastOperands = $true
    $BranchStudy = 'targetstatic'
    $FetchValidStudy = 'retime'
    $RasDepth = '1'
}
if ($TimingOpt -eq 'load') {
    if ($LoadBypassStudy -ne 'none') { throw 'TimingOpt load requires LoadBypassStudy none' }
    $LoadSelectStudy = 'fullfinal'
}
if (!$PSBoundParameters.ContainsKey('LoadSelectStudy') -and $LoadBypassStudy -eq 'both') {
    $LoadSelectStudy = 'finalmux'
}
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$upstream = Join-Path (Split-Path $root -Parent) 'upstream'
if (!(Test-Path -LiteralPath $upstream)) { $upstream = 'D:/2026work/Vex/upstream' }
if (@(@($Harvard, $V21, $Bypass, $TwoStage, $TwoStageBypass, $TwoStageBarrel, $TwoStageMulDiv, $DirectDBus, $TwoStageBypassDirect, $MuraxDefault, $TwoStageNoBypassDirect, $TwoStageNoInjector, $TwoStageAsyncInjector, $TwoStageNoInjectorSync, $TwoStageNoBypassNoInjectorSync) | Where-Object { $_ }).Count -gt 1) { throw 'Choose one variant' }
if ($TimingOpt -ne 'none' -and ($RasDepth -ne '1' -or $FetchValidStudy -ne 'retime' -or $PcFeedbackStudy -ne 'none')) {
    throw 'TimingOpt requires RasDepth 1, FetchValidStudy retime and PcFeedbackStudy none'
}
if ($RasDepth -ne '0' -and (!$Harvard -or !$ThreeStage -or !$FastAddress -or !$FastOperands -or $BranchStudy -ne 'targetstatic')) {
    throw 'RAS requires Harvard, ThreeStage, FastAddress, FastOperands and targetstatic'
}
if ($FastOperands -and (!$ThreeStage -or !$AluOnlyMemoryBypass -or !$FastFetchEnable)) { throw 'FastOperands requires -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable' }
if ($FastAddress -and (!$ThreeStage -or !$AluOnlyMemoryBypass -or !$FastFetchEnable)) { throw 'FastAddress requires -ThreeStage -AluOnlyMemoryBypass -FastFetchEnable' }
if ($FastFetchEnable -and (!$ThreeStage -or $NoMemoryBypass)) { throw 'FastFetchEnable requires -ThreeStage without -NoMemoryBypass' }
if ($AluOnlyMemoryBypass -and (!$ThreeStage -or $NoMemoryBypass)) { throw 'AluOnlyMemoryBypass requires -ThreeStage without -NoMemoryBypass' }
if ($NoMemoryBypass -and !$ThreeStage) { throw 'NoMemoryBypass requires -ThreeStage' }
if ($ThreeStage -and (!$Harvard -or $FetchMode -ne 'default')) { throw 'ThreeStage requires -Harvard with default FetchMode' }
if (!$Harvard -and $FetchMode -ne 'default') { throw 'FetchMode requires -Harvard' }
$variant = if ($AluOnlyMemoryBypass) { 'jtag_harvard_three_stage_alu' } elseif ($NoMemoryBypass) { 'jtag_harvard_three_stage_nomb' } elseif ($ThreeStage) { 'jtag_harvard_three_stage' } elseif ($Harvard -and $FetchMode -ne 'default') { "jtag_harvard_$FetchMode" } elseif ($Harvard) { 'jtag_harvard' } elseif ($V21) { 'jtag_v21_final' } elseif ($TwoStageNoBypassNoInjectorSync) { 'jtag_two_stage_no_bypass_no_injector_sync' } elseif ($TwoStageNoInjectorSync) { 'jtag_two_stage_no_injector_sync' } elseif ($TwoStageAsyncInjector) { 'jtag_two_stage_async_injector' } elseif ($TwoStageNoInjector) { 'jtag_two_stage_no_injector' } elseif ($TwoStageNoBypassDirect) { 'jtag_two_stage_no_bypass_direct' } elseif ($MuraxDefault) { 'jtag' } elseif ($DirectDBus) { 'jtag_direct_dbus' } elseif ($TwoStageMulDiv) { 'jtag_two_stage_muldiv' } elseif ($TwoStageBarrel) { 'jtag_two_stage_barrel' } elseif ($TwoStageBypass) { 'jtag_two_stage_bypass' } elseif ($TwoStage) { 'jtag_two_stage' } elseif ($Bypass) { 'jtag_bypass' } elseif ($TwoStageBypassDirect) { 'jtag_two_stage_bypass_direct' } else { 'jtag_two_stage_no_injector_sync' }
$entry = if ($Harvard) { 'MuraxTangNano4KJtagHarvard' } elseif ($V21) { 'MuraxTangNano4KJtagV21' } elseif ($TwoStageNoBypassNoInjectorSync) { 'MuraxTangNano4KJtagTwoStageNoBypassNoInjectorSync' } elseif ($TwoStageNoInjectorSync) { 'MuraxTangNano4KJtagTwoStageNoInjectorSync' } elseif ($TwoStageAsyncInjector) { 'MuraxTangNano4KJtagTwoStageAsyncInjector' } elseif ($TwoStageNoInjector) { 'MuraxTangNano4KJtagTwoStageNoInjector' } elseif ($TwoStageNoBypassDirect) { 'MuraxTangNano4KJtagTwoStageNoBypassDirect' } elseif ($MuraxDefault) { 'MuraxTangNano4KJtag' } elseif ($DirectDBus) { 'MuraxTangNano4KJtagTwoStageDirectDBus' } elseif ($TwoStageMulDiv) { 'MuraxTangNano4KJtagTwoStageMulDiv' } elseif ($TwoStageBarrel) { 'MuraxTangNano4KJtagTwoStageBarrel' } elseif ($TwoStageBypass) { 'MuraxTangNano4KJtagTwoStageBypass' } elseif ($TwoStage) { 'MuraxTangNano4KJtagTwoStage' } elseif ($Bypass) { 'MuraxTangNano4KJtagBypass' } elseif ($TwoStageBypassDirect) { 'MuraxTangNano4KJtagTwoStageBypassDirect' } else { 'MuraxTangNano4KJtagTwoStageNoInjectorSync' }
if ($FastFetchEnable) { $variant += '_fast' }
if ($FastAddress) { $variant += '_addr' }
if ($FastOperands) { $variant += '_sel' }
if ($BypassStudy -ne 'full' -and !$Optimized) { throw 'BypassStudy requires V22' }
$env:VEX_SRC2_RS2_MUX = if ($V24) { '1' } else { '0' }
$env:VEX_DATA_SP4K = if ($V23 -or $V24) { '1' } else { '0' }
$env:VEX_V23_BOOT_HEX = Join-Path $root "src/main/ressource/hex/muraxV23Boot.hex"
$env:VEX_BYPASS_STUDY = $BypassStudy
$env:VEX_TIMING_OPT = $TimingOpt
$env:VEX_RAS_DEPTH = $RasDepth
$env:VEX_FETCH_VALID_STUDY = $FetchValidStudy
$env:VEX_PC_FEEDBACK_STUDY = $PcFeedbackStudy
$env:VEX_TIMING_STUDY = $TimingStudy
$env:VEX_LOAD_SELECT_STUDY = $LoadSelectStudy
$env:VEX_LOAD_BYPASS_STUDY = $LoadBypassStudy
$env:VEX_BRANCH_STUDY = $BranchStudy
if ($BranchStudy -ne 'none') { $variant += "_study_$BranchStudy" }
if ($LoadBypassStudy -ne "none") { $variant += "_load_$LoadBypassStudy" }
if ($LoadSelectStudy -ne "legacy") { $variant += "_select_$LoadSelectStudy" }
if ($TimingStudy -ne "none") { $variant += "_timing_$TimingStudy" }
if ($PcFeedbackStudy -ne "none") { $variant += "_pc_$PcFeedbackStudy" }
if ($FetchValidStudy -ne "none") { $variant += "_valid_$FetchValidStudy" }
if ($RasDepth -ne "0") { $variant += "_ras_$RasDepth" }
if ($TimingOpt -ne "none") { $variant += "_opt_$TimingOpt" }
if ($V24) { $variant += '_v24' } elseif ($V23) { $variant += '_v23' } elseif ($Optimized) { $variant += '_v22' }
if (!$V23 -and !$V24 -and $BypassStudy -ne 'full') { $variant += "_bypass_$BypassStudy" }
$out = Join-Path $root "build/${variant}_no_uart"
$generated = Join-Path $out 'generated'
$javaHome = 'C:/Program Files/Eclipse Adoptium/jdk-17.0.21.10002-hotspot'
$java = Join-Path $javaHome 'bin/java.exe'
$launcher = Join-Path $root 'build/sbt-launch-1.6.0.jar'
if ($FastAddress -or $FastOperands) {
    if (!(Test-Path -LiteralPath $launcher)) {
        New-Item -ItemType Directory -Force -Path (Split-Path $launcher -Parent) | Out-Null
        Copy-Item -LiteralPath (Join-Path (Split-Path $root -Parent) 'harvard-split/build/sbt-launch-1.6.0.jar') -Destination $launcher
    }
    $stage = Join-Path $root 'build/fast_address_sbt'
    if (!(Test-Path -LiteralPath (Join-Path $stage 'build.sbt'))) {
        New-Item -ItemType Directory -Force -Path (Join-Path $stage 'project'), (Join-Path $stage 'src') | Out-Null
        Copy-Item -LiteralPath (Join-Path $upstream 'build.sbt') -Destination $stage
        foreach ($file in @('build.properties', 'plugins.sbt')) {
            Copy-Item -LiteralPath (Join-Path $upstream "project/$file") -Destination (Join-Path $stage 'project')
        }
        Copy-Item -LiteralPath (Join-Path $upstream 'src/main') -Destination (Join-Path $stage 'src') -Recurse
    }
    $fetchStudy = if ($BranchStudy -eq 'targetstatic') {
        if ($PcFeedbackStudy -in @('flat','combo')) { 'flat' } else { 'opt3' }
    } else { 'none' }
    & python -B (Join-Path $root 'script/harvard/patch_branch_fetch.py') $stage $fetchStudy
    if ($LASTEXITCODE -ne 0) { throw 'Fetch experiment patch failed' }
    & python -B (Join-Path $root 'script/harvard/patch_raw_regfile.py') $stage $LoadSelectStudy
    if ($LASTEXITCODE -ne 0) { throw 'Register file patch failed' }
    & python -B (Join-Path $root 'script/harvard/patch_ras_fetch.py') $stage $RasDepth
    if ($LASTEXITCODE -ne 0) { throw 'RAS experiment patch failed' }
    & python -B (Join-Path $root 'script/harvard/patch_timing_fetch.py') $stage $TimingOpt
    if ($LASTEXITCODE -ne 0) { throw 'Timing experiment patch failed' }
    & python -B (Join-Path $root 'script/jtag_port/patch_prediction.py') $stage
    if ($LASTEXITCODE -ne 0) { throw 'Prediction fix failed' }
    $upstream = $stage
}
$gowin = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe'
$gwJtag = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/data/ipcores/gw_jtag.v'
foreach ($required in @($java, $launcher, $upstream, $gowin, $gwJtag)) {
    if (!(Test-Path -LiteralPath $required)) { throw "Missing $required" }
}
# Keep the upstream checkout unchanged. Cache the private source tree by revision.
if (!$FastAddress -and !$FastOperands) {
    $revision = (& git -C $upstream rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Cannot identify upstream revision' }
    $dirty = @(& git -C $upstream status --porcelain --untracked-files=all -- src/main build.sbt project)
    if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect upstream source status' }
    $stageKey = if ($dirty.Count) { [Guid]::NewGuid().ToString('N') } else { $revision }
    $stage = Join-Path $root "build/formal_prediction_sbt_$stageKey"
    if (!(Test-Path -LiteralPath (Join-Path $stage 'src/main/scala/vexriscv/plugin/Fetcher.scala'))) {
        New-Item -ItemType Directory -Force -Path (Join-Path $stage 'project'), (Join-Path $stage 'src') | Out-Null
        Copy-Item -LiteralPath (Join-Path $upstream 'build.sbt') -Destination $stage
        foreach ($file in @('build.properties', 'plugins.sbt')) {
            Copy-Item -LiteralPath (Join-Path $upstream "project/$file") -Destination (Join-Path $stage 'project')
        }
        Copy-Item -LiteralPath (Join-Path $upstream 'src/main') -Destination (Join-Path $stage 'src') -Recurse
    }
    & python -B (Join-Path $root 'script/jtag_port/patch_prediction.py') $stage
    if ($LASTEXITCODE -ne 0) { throw 'Prediction fix failed' }
}
New-Item -ItemType Directory -Force -Path $generated | Out-Null
Copy-Item -LiteralPath $gwJtag -Destination (Join-Path $out 'gw_jtag.v') -Force
$env:JAVA_HOME = $javaHome
$source = (Join-Path $root 'src/main/scala').Replace('\', '/')
$output = $generated.Replace('\', '/')
Push-Location $stage
try {
    $mode = if ($FastOperands -and $FastAddress) { ' three_alu_fast_both' } elseif ($FastOperands) { ' three_alu_fast_sel' } elseif ($FastAddress) { ' three_alu_fast_addr' } elseif ($FastFetchEnable -and $AluOnlyMemoryBypass) { ' three_alu_fast' } elseif ($FastFetchEnable) { ' three_fast' } elseif ($AluOnlyMemoryBypass) { ' three_alu' } elseif ($NoMemoryBypass) { ' three_nomb' } elseif ($ThreeStage) { ' three' } elseif ($Harvard -and $FetchMode -ne 'default') { " $FetchMode" } else { '' }
    & $java '-Dsbt.supershell=false' '-Dsbt.log.noformat=true' '-jar' $launcher "set Compile / unmanagedSourceDirectories += file(`"$source`")" "runMain vexriscv.demo.$entry $output$mode"
    if ($LASTEXITCODE -ne 0) { throw 'RTL generation failed' }
} finally { Pop-Location }
$rtl = Join-Path $generated 'MuraxJtag.v'
$contents = [IO.File]::ReadAllText($rtl)
if (!$contents.Contains('`define SYNTHESIS')) {
    [IO.File]::WriteAllText($rtl, '`define SYNTHESIS' + [Environment]::NewLine + $contents, [Text.UTF8Encoding]::new($false))
}
$bins = @(Get-ChildItem -LiteralPath $generated -Filter '*.bin' -File)
if (!$bins.Count) { throw 'No RAM initialization files generated' }
foreach ($bin in $bins) { Copy-Item -LiteralPath $bin.FullName -Destination $out -Force }
$project = @'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE gowin-fpga-project>
<Project><Template>FPGA</Template><Version>5</Version>
<Device name="GW1NSR-4C" pn="GW1NSR-LV4CQN48PC6/I5">gw1nsr4c-000</Device>
<FileList>
<File path="generated/MuraxJtag.v" type="file.verilog" enable="1"/>
<File path="gw_jtag.v" type="file.verilog" enable="1"/>
<File path="../../src/jtag/jtag_user1_word_loader_ram.v" type="file.verilog" enable="1"/>
<File path="../../src/jtag/jtag_user1_word_loader_sync_ip.v" type="file.verilog" enable="1"/>
<File path="../../src/jtag/murax_tangnano4k_jtag.v" type="file.verilog" enable="1"/>
<File path="../../src/jtag/murax_tangnano4k_jtag.cst" type="file.cst" enable="1"/>
<File path="../../src/jtag/murax_tangnano4k_jtag.sdc" type="file.sdc" enable="1"/>
</FileList></Project>
'@
$tcl = "open_project murax_jtag.gprj`nset_option -verilog_std sysv2017`nset_option -top_module murax_tangnano4k_jtag`nset_option -use_jtag_as_gpio 0`nset_option -bit_security 0`nrun all`nexit`n"
if ($V23 -or $V24) { $project = $project.Replace('../../src/jtag/murax_tangnano4k_jtag.v', '../../src/jtag/murax_tangnano4k_jtag_v23.v') }
if ($TimingStudy -in @('hold','combo')) {
    & python -B (Join-Path $root 'script/harvard/prepare_loader_grant.py') $root $out
    if ($LASTEXITCODE -ne 0) { throw 'Loader wrapper preparation failed' }
    $project = $project.Replace('../../src/jtag/murax_tangnano4k_jtag.v', 'murax_tangnano4k_jtag.v')
}
[IO.File]::WriteAllText((Join-Path $out 'murax_jtag.gprj'), $project, [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Join-Path $out 'run.tcl'), $tcl, [Text.UTF8Encoding]::new($false))
if ($GenerateOnly) { exit 0 }
Push-Location $out
try {
    & $gowin 'run.tcl' 2>&1 | Tee-Object -FilePath 'gowin.log'
    if ($LASTEXITCODE -ne 0 -or !(Select-String -Path 'gowin.log' -Pattern 'Bitstream generation completed' -Quiet)) {
        throw 'Gowin build failed'
    }
} finally { Pop-Location }
