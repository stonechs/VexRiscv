param([switch]$GenerateOnly, [switch]$V21, [switch]$Bypass, [switch]$TwoStage, [switch]$TwoStageBypass, [switch]$TwoStageBarrel, [switch]$TwoStageMulDiv, [switch]$DirectDBus, [switch]$TwoStageBypassDirect, [switch]$MuraxDefault, [switch]$TwoStageNoBypassDirect, [switch]$TwoStageNoInjector, [switch]$TwoStageAsyncInjector, [switch]$TwoStageNoInjectorSync, [switch]$TwoStageNoBypassNoInjectorSync)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$upstream = Join-Path (Split-Path $root -Parent) 'upstream'
if (@(@($V21, $Bypass, $TwoStage, $TwoStageBypass, $TwoStageBarrel, $TwoStageMulDiv, $DirectDBus, $TwoStageBypassDirect, $MuraxDefault, $TwoStageNoBypassDirect, $TwoStageNoInjector, $TwoStageAsyncInjector, $TwoStageNoInjectorSync, $TwoStageNoBypassNoInjectorSync) | Where-Object { $_ }).Count -gt 1) { throw 'Choose one variant' }
$variant = if ($V21) { 'jtag_v21_final' } elseif ($TwoStageNoBypassNoInjectorSync) { 'jtag_two_stage_no_bypass_no_injector_sync' } elseif ($TwoStageNoInjectorSync) { 'jtag_two_stage_no_injector_sync' } elseif ($TwoStageAsyncInjector) { 'jtag_two_stage_async_injector' } elseif ($TwoStageNoInjector) { 'jtag_two_stage_no_injector' } elseif ($TwoStageNoBypassDirect) { 'jtag_two_stage_no_bypass_direct' } elseif ($MuraxDefault) { 'jtag' } elseif ($DirectDBus) { 'jtag_direct_dbus' } elseif ($TwoStageMulDiv) { 'jtag_two_stage_muldiv' } elseif ($TwoStageBarrel) { 'jtag_two_stage_barrel' } elseif ($TwoStageBypass) { 'jtag_two_stage_bypass' } elseif ($TwoStage) { 'jtag_two_stage' } elseif ($Bypass) { 'jtag_bypass' } elseif ($TwoStageBypassDirect) { 'jtag_two_stage_bypass_direct' } else { 'jtag_two_stage_no_injector_sync' }
$entry = if ($V21) { 'MuraxTangNano4KJtagV21' } elseif ($TwoStageNoBypassNoInjectorSync) { 'MuraxTangNano4KJtagTwoStageNoBypassNoInjectorSync' } elseif ($TwoStageNoInjectorSync) { 'MuraxTangNano4KJtagTwoStageNoInjectorSync' } elseif ($TwoStageAsyncInjector) { 'MuraxTangNano4KJtagTwoStageAsyncInjector' } elseif ($TwoStageNoInjector) { 'MuraxTangNano4KJtagTwoStageNoInjector' } elseif ($TwoStageNoBypassDirect) { 'MuraxTangNano4KJtagTwoStageNoBypassDirect' } elseif ($MuraxDefault) { 'MuraxTangNano4KJtag' } elseif ($DirectDBus) { 'MuraxTangNano4KJtagTwoStageDirectDBus' } elseif ($TwoStageMulDiv) { 'MuraxTangNano4KJtagTwoStageMulDiv' } elseif ($TwoStageBarrel) { 'MuraxTangNano4KJtagTwoStageBarrel' } elseif ($TwoStageBypass) { 'MuraxTangNano4KJtagTwoStageBypass' } elseif ($TwoStage) { 'MuraxTangNano4KJtagTwoStage' } elseif ($Bypass) { 'MuraxTangNano4KJtagBypass' } elseif ($TwoStageBypassDirect) { 'MuraxTangNano4KJtagTwoStageBypassDirect' } else { 'MuraxTangNano4KJtagTwoStageNoInjectorSync' }
$out = Join-Path $root "build/${variant}_no_uart"
$generated = Join-Path $out 'generated'
$javaHome = 'C:/Program Files/Eclipse Adoptium/jdk-17.0.21.10002-hotspot'
$java = Join-Path $javaHome 'bin/java.exe'
$launcher = Join-Path $root 'build/sbt-launch-1.6.0.jar'
$gowin = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe'
$gwJtag = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/data/ipcores/gw_jtag.v'
foreach ($required in @($java, $launcher, $upstream, $gowin, $gwJtag)) {
    if (!(Test-Path -LiteralPath $required)) { throw "Missing $required" }
}
# Keep the upstream checkout unchanged. Cache the private source tree by revision.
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
& python -B (Join-Path $root 'tools/jtag_port/patch_prediction.py') $stage
if ($LASTEXITCODE -ne 0) { throw 'Prediction fix failed' }
New-Item -ItemType Directory -Force -Path $generated | Out-Null
Copy-Item -LiteralPath $gwJtag -Destination (Join-Path $out 'gw_jtag.v') -Force
$env:JAVA_HOME = $javaHome
$source = (Join-Path $root 'src/main/scala').Replace('\', '/')
$output = $generated.Replace('\', '/')
Push-Location $stage
try {
    & $java '-Dsbt.supershell=false' '-Dsbt.log.noformat=true' '-jar' $launcher "set Compile / unmanagedSourceDirectories += file(`"$source`")" "runMain vexriscv.demo.$entry $output"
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
