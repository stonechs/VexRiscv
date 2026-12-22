param(
    [switch]$GenerateOnly,
    [switch]$OriginalV28,
    [switch]$AllLoadFast,
    [switch]$LwOnlyFast,
    [switch]$EarlyRs1,
    [ValidatePattern('^v28[a-zA-Z0-9_]*_soc$|^v28_soc$')][string]$OutputName = 'v28_ready_restored_soc',
    [string]$Upstream = '',
    [string]$SbtLauncher = ''
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (!$Upstream) {
    $Upstream = Join-Path $root '../upstream'
    if (!(Test-Path -LiteralPath $Upstream)) { $Upstream = 'D:/2026work/Vex/upstream' }
}
$upstream = $Upstream
$javaHome = 'C:/Program Files/Eclipse Adoptium/jdk-17.0.21.10002-hotspot'
$java = Join-Path $javaHome 'bin/java.exe'
if (!$SbtLauncher) {
    $SbtLauncher = Join-Path $root 'build/sbt-launch-1.6.0.jar'
    if (!(Test-Path -LiteralPath $SbtLauncher)) {
        $SbtLauncher = 'D:/2026work/Vex/murax_tangnano4k/build/sbt-launch-1.6.0.jar'
    }
}
$launcher = $SbtLauncher
$gowin = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe'
$jtag = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/data/ipcores/gw_jtag.v'
foreach ($path in @($upstream, $java, $launcher, $gowin, $jtag)) {
    if (!(Test-Path -LiteralPath $path)) { throw "Missing $path" }
}
$work = Join-Path $root $(if ($OutputName -eq 'v28_soc') { 'build/v28_sbt' } else { "build/${OutputName}_sbt" })
$stage = Join-Path $work 'build/fast_address_sbt'
$local = Join-Path $work 'local'
$out = Join-Path $root "build/$OutputName"
$generated = Join-Path $out 'generated'
if (!(Test-Path (Join-Path $stage 'build.sbt'))) {
    New-Item -ItemType Directory -Force (Join-Path $stage 'project'), (Join-Path $stage 'src') | Out-Null
    Copy-Item (Join-Path $upstream 'build.sbt') $stage
    foreach ($file in @('build.properties', 'plugins.sbt')) {
        Copy-Item (Join-Path $upstream "project/$file") (Join-Path $stage 'project')
    }
    Copy-Item (Join-Path $upstream 'src/main') (Join-Path $stage 'src') -Recurse
}
function Invoke-V26Patch($script, $arguments) {
    & python -B $script $stage @arguments
    if ($LASTEXITCODE) { throw "Patch failed: $script" }
}
Invoke-V26Patch (Join-Path $root 'script/harvard/patch_branch_fetch.py') @('opt3')
Invoke-V26Patch (Join-Path $root 'script/harvard/patch_raw_regfile.py') @('legacy')
Invoke-V26Patch (Join-Path $root 'script/harvard/patch_ras_fetch.py') @('0')
Invoke-V26Patch (Join-Path $root 'script/harvard/patch_timing_fetch.py') @('none')
Invoke-V26Patch (Join-Path $root 'script/jtag_port/patch_prediction.py') @()
Invoke-V26Patch (Join-Path $root 'script/release_v28/patch_load_formatted.py') @()
# Preserve upstream STATIC decode prediction and the firing handshake fix.
New-Item -ItemType Directory -Force $local, $generated | Out-Null
Copy-Item (Join-Path $root 'src/main/scala/*') $local -Recurse -Force
foreach ($file in @('PredecodedSrcPlugin.scala', 'MuraxDataSp4k.scala')) {
    Copy-Item (Join-Path $root "script/release_v28/scala/$file") (Join-Path $local 'vexriscv/demo') -Force
}
$env:JAVA_HOME = $javaHome
$env:VEX_DATA_SP4K = '1'
$env:VEX_SRC2_RS2_MUX = '1'
$env:VEX_V23_BOOT_HEX = Join-Path $root 'src/main/ressource/hex/muraxV23Boot.hex'
$env:VEX_BYPASS_STUDY = 'alu'
$env:VEX_TIMING_OPT = 'none'
$env:VEX_RAS_DEPTH = '0'
$env:VEX_FETCH_VALID_STUDY = 'retime'
$env:VEX_PC_FEEDBACK_STUDY = 'none'
$env:VEX_TIMING_STUDY = 'none'
$env:VEX_LOAD_SELECT_STUDY = 'legacy'
if ($LwOnlyFast -and ($OriginalV28 -or $AllLoadFast)) { throw 'Conflicting Load bypass options' }
$env:VEX_LOAD_BYPASS_STUDY = if ($LwOnlyFast) { 'lwonly' } else { 'none' }
$env:VEX_BRANCH_STUDY = 'targetstatic'
$source = $local.Replace('\', '/')
$output = $generated.Replace('\', '/')
$previousShiftSetting = $env:VEX_COARSE_FINE_SHIFT
$previousPipeline = $env:VEX_PIPELINED_SHIFT
$env:VEX_PIPELINED_SHIFT = '1'
$env:VEX_COARSE_FINE_SHIFT = '1'
$previousBypass = $env:VEX_EXPERIMENT_BYPASS
$previousReady = $env:VEX_SIMPLIFY_CMD_READY
$previousEarlyRs1 = $env:VEX_EARLY_RS1
$env:VEX_SIMPLIFY_CMD_READY = if ($OriginalV28) { '0' } else { '1' }
$env:VEX_EARLY_RS1 = if ($EarlyRs1 -and !$OriginalV28) { '1' } else { '0' }
$env:VEX_EXPERIMENT_BYPASS = 'load'
$previousLoadPath = $env:VEX_EXPERIMENT_LOAD_PATH
$env:VEX_EXPERIMENT_LOAD_PATH = 'formatted'
$previousStride = $env:VEX_SHIFT_STRIDE
$env:VEX_SHIFT_STRIDE = '8'
Push-Location $stage
try {
    & $java '-Dsbt.supershell=false' '-Dsbt.log.noformat=true' '-jar' $launcher "set Compile / unmanagedSourceDirectories += file(`"$source`")" "runMain vexriscv.demo.MuraxTangNano4KJtagHarvard $output three_alu_fast_sel_muldiv"
    if ($LASTEXITCODE) { throw 'RTL generation failed' }
} finally {
    Pop-Location
    $env:VEX_COARSE_FINE_SHIFT = $previousShiftSetting
    $env:VEX_PIPELINED_SHIFT = $previousPipeline
    $env:VEX_SHIFT_STRIDE = $previousStride
    $env:VEX_EXPERIMENT_BYPASS = $previousBypass
    $env:VEX_SIMPLIFY_CMD_READY = $previousReady
    $env:VEX_EARLY_RS1 = $previousEarlyRs1
    $env:VEX_EXPERIMENT_LOAD_PATH = $previousLoadPath
}
$rtl = Join-Path $generated 'MuraxJtag.v'
$contents = [IO.File]::ReadAllText($rtl)
if (!$contents.Contains('`define SYNTHESIS')) {
    [IO.File]::WriteAllText($rtl, '`define SYNTHESIS' + [Environment]::NewLine + $contents, [Text.UTF8Encoding]::new($false))
}
Copy-Item $jtag (Join-Path $out 'gw_jtag.v') -Force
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
<File path="../../src/jtag/murax_tangnano4k_jtag_v23.v" type="file.verilog" enable="1"/>
<File path="../../src/jtag/murax_tangnano4k_jtag.cst" type="file.cst" enable="1"/>
<File path="../../src/jtag/murax_tangnano4k_jtag.sdc" type="file.sdc" enable="1"/>
</FileList></Project>
'@
[IO.File]::WriteAllText((Join-Path $out 'murax_jtag.gprj'), $project)
$tcl = "open_project murax_jtag.gprj`nset_option -verilog_std sysv2017`nset_option -top_module murax_tangnano4k_jtag`nset_option -use_jtag_as_gpio 0`nset_option -bit_security 0`nset_option -gen_verilog_sim_netlist 1`nrun all`nexit`n"
[IO.File]::WriteAllText((Join-Path $out 'run.tcl'), $tcl)
if ($GenerateOnly) { return }
Push-Location $out
try {
    & $gowin 'run.tcl' 2>&1 | Tee-Object -FilePath 'gowin.log'
    if ($LASTEXITCODE -or !(Select-String -Path 'gowin.log' -Pattern 'Bitstream generation completed' -Quiet)) {
        throw 'Gowin build failed'
    }
    $simulationNetlist = Join-Path $out 'impl/pnr/murax_jtag.vo'
    if (!(Test-Path -LiteralPath $simulationNetlist)) { throw 'Post-PnR Verilog netlist missing' }
    $netlistText = [IO.File]::ReadAllText($simulationNetlist)
    if ($netlistText.Contains('`pragma protect') -or !$netlistText.Contains('module murax_tangnano4k_jtag')) {
        throw 'Post-PnR Verilog netlist is encrypted or invalid'
    }
    $netlistDirectory = Join-Path $out 'netlist'
    New-Item -ItemType Directory -Force $netlistDirectory | Out-Null
    Copy-Item -LiteralPath $simulationNetlist -Destination (Join-Path $netlistDirectory 'murax_jtag_post_pnr.v') -Force
} finally { Pop-Location }
