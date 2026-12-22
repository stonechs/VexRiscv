param(
    [switch]$GenerateOnly,
    [switch]$TimingDecision,
    [switch]$BusLoaderGuard,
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
$work = Join-Path $root $(if ($env:VEX_RELEASE_V452 -eq '1') { 'build/v452_sbt' } elseif ($env:VEX_RELEASE_V451 -eq '1') { 'build/v451_sbt' } elseif ($env:VEX_RELEASE_V445 -eq '1') { 'build/v445_sbt' } elseif ($env:VEX_RELEASE_V442 -eq '1') { 'build/v442_sbt' } elseif ($env:VEX_RELEASE_V441 -eq '1') { 'build/v441_sbt' } elseif ($env:VEX_RELEASE_V44 -eq '1') { 'build/v44_sbt' } else { 'build/exp_static_load_sbt' })
if ($env:VEX_BUILD_DIRECTORY) { $work = Join-Path $root 'build/v453_sbt' }
if ($env:VEX_SBT_DIRECTORY) { $work = $env:VEX_SBT_DIRECTORY }
$stage = Join-Path $work 'build/fast_address_sbt'
$local = Join-Path $work 'local'
$out = Join-Path $root $(if ($env:VEX_RELEASE_V442 -eq '1') { 'build/v442_soc' } elseif ($env:VEX_RELEASE_V441 -eq '1') { 'build/v441_soc' } elseif ($env:VEX_RELEASE_V44 -eq '1') { 'build/v44_soc' } elseif ($env:VEX_RELEASE_V431 -eq '1') { 'build/v43_user2_sys_soc' } elseif ($env:VEX_RELEASE_V43 -eq '1') { 'build/v43_soc' } elseif ($env:VEX_RELEASE_V423 -eq '1') { 'build/v423_soc' } elseif ($env:VEX_RELEASE_V422 -eq '1') { 'build/v422_soc' } elseif ($env:VEX_RELEASE_V421 -eq '1') { 'build/v421_soc' } elseif ($env:VEX_RELEASE_V42 -eq '1') { 'build/v42_soc' } elseif ($BusLoaderGuard) { 'build/v31_soc' } elseif ($TimingDecision) { 'build/v302_soc' } else { 'build/exp_static_load_soc' })
if ($env:VEX_RELEASE_V443 -eq '1' -and $env:VEX_RELEASE_V451 -ne '1') { $out = Join-Path $root 'build/v443_soc' }
if ($env:VEX_RELEASE_V444 -eq '1') { $out = Join-Path $root 'build/v444_soc' }
if ($env:VEX_RELEASE_V445 -eq '1') { $out = Join-Path $root 'build/v445_soc' }
if ($env:VEX_RELEASE_V451 -eq '1') { $out = Join-Path $root 'build/v451_soc' }
if ($env:VEX_RELEASE_V452 -eq '1') { $out = Join-Path $root 'build/v452_soc' }
if ($env:VEX_BUILD_DIRECTORY) { $out = $env:VEX_BUILD_DIRECTORY }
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
$fetchMuxStyle = if ($env:VEX_FETCH_MUX_STYLE -eq 'flat') { 'flat' } else { 'opt3' }
Invoke-V26Patch (Join-Path $root 'script/harvard/patch_branch_fetch.py') @($fetchMuxStyle)
$rawMode = if (($env:VEX_RESOURCE_STUDY -split ',') -contains 'bypass') { 'onehot' } else { 'legacy' }
Invoke-V26Patch (Join-Path $root 'script/harvard/patch_raw_regfile.py') @($rawMode)
Invoke-V26Patch (Join-Path $root 'script/harvard/patch_ras_fetch.py') @('0')
Invoke-V26Patch (Join-Path $root 'script/harvard/patch_timing_fetch.py') @('none')
Invoke-V26Patch (Join-Path $root 'script/jtag_port/patch_prediction.py') @()
Invoke-V26Patch (Join-Path $root 'script/release_v28/patch_load_formatted.py') @()
New-Item -ItemType Directory -Force $local, $generated | Out-Null
Copy-Item (Join-Path $root 'src/main/scala/*') $local -Recurse -Force
foreach ($file in @('PredecodedSrcPlugin.scala', 'MuraxDataSp4k.scala')) {
    Copy-Item (Join-Path $root "script/release_v28/scala/$file") (Join-Path $local 'vexriscv/demo') -Force
}
if ($env:VEX_RELEASE_V441 -eq '1') {
    Copy-Item (Join-Path $root 'script/release_v441/scala/MuraxHarvardJtag.scala') (Join-Path $local 'vexriscv/demo/MuraxHarvardJtag.scala') -Force
}
if ($env:VEX_RELEASE_V442 -eq '1') {
    foreach ($file in @('MuraxHarvardJtag.scala', 'MuraxInstructionDualPort.scala', 'MuraxTangNano4KJtagHarvard.scala', 'MuraxCompactTimer.scala')) {
        Copy-Item (Join-Path $root "script/release_v442/scala/$file") (Join-Path $local 'vexriscv/demo') -Force
    }
}
if ($env:VEX_RELEASE_V445 -eq '1') {
    $socSource = if ($env:VEX_RELEASE_V451 -eq '1') { 'script/release_v451/MuraxHarvardJtag.scala' } else { 'script/release_v445/MuraxHarvardJtag.scala' }
    Copy-Item (Join-Path $root $socSource) (Join-Path $local 'vexriscv/demo/MuraxHarvardJtag.scala') -Force
    Copy-Item (Join-Path $root 'script/release_v445/MuraxInstructionDualPort.scala') (Join-Path $local 'vexriscv/demo/MuraxInstructionDualPort.scala') -Force
}
$env:JAVA_HOME = $javaHome
$env:VEX_DATA_SP4K = '1'
$env:VEX_SRC2_RS2_MUX = '1'
$env:VEX_V23_BOOT_HEX = if ($env:VEX_RELEASE_V442 -eq '1') { Join-Path $root 'script/release_v442/boot.hex' } else { Join-Path $root 'src/main/ressource/hex/muraxV23Boot.hex' }
$env:VEX_BYPASS_STUDY = 'alu'
$env:VEX_TIMING_OPT = 'none'
$env:VEX_RAS_DEPTH = '0'
$env:VEX_FETCH_VALID_STUDY = 'retime'
$env:VEX_PC_FEEDBACK_STUDY = if ($TimingDecision) { 'decision' } else { 'none' }
$env:VEX_TIMING_STUDY = 'none'
$env:VEX_LOAD_SELECT_STUDY = 'legacy'
$env:VEX_LOAD_BYPASS_STUDY = 'none'
$env:VEX_BRANCH_STUDY = 'targetstatic'
# Experiment: static prediction and formatted Load MEM-to-EX bypass.
$env:VEX_PIPELINED_SHIFT = '1'
$env:VEX_COARSE_FINE_SHIFT = '0'
$env:VEX_EXPERIMENT_BYPASS = 'load'
$env:VEX_EXPERIMENT_LOAD_PATH = 'formatted'
$env:VEX_EARLY_RS1 = '0'
$env:VEX_SIMPLIFY_CMD_READY = '0'
$env:VEX_FAST_BUS_HITS = if ($BusLoaderGuard -and $env:VEX_SERIAL_BUS_HITS -ne '1') { '1' } else { '0' }
$env:VEX_BUS_LOADER_GUARD = if ($BusLoaderGuard) { '1' } else { '0' }
$env:VEX_SHIFT_STRIDE = '8'
$env:VEX_REGISTER_REDIRECT = '0'
$source = $local.Replace('\', '/')
$output = $generated.Replace('\', '/')
Push-Location $stage
try {
    & $java '-Dsbt.supershell=false' '-Dsbt.log.noformat=true' '-jar' $launcher "set Compile / unmanagedSourceDirectories += file(`"$source`")" "runMain vexriscv.demo.MuraxTangNano4KJtagHarvard $output three_alu_fast_sel_muldiv"
    if ($LASTEXITCODE) { throw 'RTL generation failed' }
} finally { Pop-Location }
$rtl = Join-Path $generated 'MuraxJtag.v'
if ($env:VEX_RELEASE_V43 -eq '1' -and $env:VEX_RELEASE_V442 -ne '1') {
    & python -B (Join-Path $root 'script/release_v43/patch_apb_prdata.py') $rtl
    if ($LASTEXITCODE) { throw 'V4.3 APB PRDATA patch failed' }
}
if ($env:VEX_RELEASE_V443 -eq '1' -and $env:VEX_RELEASE_V451 -ne '1') {
    & python -B (Join-Path $root 'script/release_v443/patch_apb_shared.py') $rtl
    if ($LASTEXITCODE) { throw 'V4.4.3 APB shared data patch failed' }
}
if ($env:VEX_RELEASE_V444 -eq '1') {
    & python -B (Join-Path $root 'script/release_v444/patch_downcounter.py') $rtl
    if ($LASTEXITCODE) { throw 'V4.4.4 downcounter patch failed' }
}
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
if ($env:VEX_RELEASE_V423 -eq '1') {
    $project = $project.Replace('murax_tangnano4k_jtag_v23.v', 'murax_tangnano4k_jtag_v423.v')
}
if ($env:VEX_RELEASE_V431 -eq '1') {
    $project = $project.Replace('murax_tangnano4k_jtag_v423.v', 'murax_tangnano4k_jtag_user2_sys.v')
}
if ($env:VEX_RELEASE_V44 -eq '1') {
    Copy-Item (Join-Path $root 'src/jtag/murax_tangnano4k_jtag_v44.cst') (Join-Path $out 'murax_v44.cst') -Force
    $project = $project.Replace('../../src/jtag/murax_tangnano4k_jtag.cst', 'murax_v44.cst')
    if ($env:VEX_RELEASE_V441 -eq '1') {
        Copy-Item (Join-Path $root 'src/jtag/murax_tangnano4k_jtag_v441.cst') (Join-Path $out 'murax_v44.cst') -Force
        $project = $project.Replace('murax_tangnano4k_jtag.sdc', 'murax_tangnano4k_jtag_v441.sdc')
        $project = $project.Replace('murax_tangnano4k_jtag_user2_sys.v', 'murax_tangnano4k_jtag_compact.v')
        if ($env:VEX_RELEASE_V442 -eq '1') {
            Copy-Item (Join-Path $root 'src/jtag/murax_tangnano4k_jtag_v442.cst') (Join-Path $out 'murax_v44.cst') -Force
            $project = $project.Replace('murax_tangnano4k_jtag_v441.sdc', 'murax_tangnano4k_jtag_v442.sdc')
        }
    }
}
if ($env:VEX_RELEASE_V445 -eq '1') {
    $boardConstraints = if ($env:VEX_RELEASE_V451 -eq '1') { 'script/release_v451/board.cst' } else { 'script/release_v445/board.cst' }
    Copy-Item (Join-Path $root $boardConstraints) (Join-Path $out 'murax_v445.cst') -Force
    Copy-Item (Join-Path $root 'script/release_v445/board.sdc') (Join-Path $out 'v445.sdc') -Force
    $project = $project.Replace('murax_v44.cst', 'murax_v445.cst')
    $project = $project.Replace('../../src/jtag/murax_tangnano4k_jtag_v442.sdc', 'v445.sdc')
    $project = $project.Replace('../../src/jtag/murax_tangnano4k_jtag_compact.v', '../../script/release_v445/top.v')
}
if ($env:VEX_RELEASE_V46 -eq '1') {
    $project = $project.Replace('../../script/release_v445/top.v', '../../script/release_v46/top.v')
    Add-Content -LiteralPath (Join-Path $out 'v445.sdc') -Value 'set_max_delay -from [get_pins {murax/system_spRam/gowinSp16*/DO*}] -to [get_pins {murax/system_instructionRam/ram_ram_*/AD*}] 36'
}
$buildRoot = [IO.Path]::GetFullPath((Join-Path $root 'build')) + [IO.Path]::DirectorySeparatorChar
if (![IO.Path]::GetFullPath($out).StartsWith($buildRoot, [StringComparison]::OrdinalIgnoreCase)) {
    $projectRoot = $root.Replace('\', '/')
    $project = $project.Replace('../../src/', "$projectRoot/src/").Replace('../../script/', "$projectRoot/script/")
}
[IO.File]::WriteAllText((Join-Path $out 'murax_jtag.gprj'), $project)
$tcl = "open_project murax_jtag.gprj`nset_option -verilog_std sysv2017`nset_option -top_module murax_tangnano4k_jtag`nset_option -use_jtag_as_gpio 0`nset_option -bit_security 0`nset_option -gen_verilog_sim_netlist 1`nrun all`nexit`n"
if ($env:VEX_RELEASE_V44 -eq '1') {
    $tcl = $tcl.Replace('run all', "set_option -place_option 2`nset_option -route_option 1`nrun all")
}
[IO.File]::WriteAllText((Join-Path $out 'run.tcl'), $tcl)
if ($env:VEX_TARGET_WIDTH -eq '14') {
    & python -B (Join-Path $root 'script/release_v46/filter_target_constraints.py') $out
    if ($LASTEXITCODE) { throw 'Target placement adjustment failed' }
}
if ($GenerateOnly) { return }
Push-Location $out
try {
    & $gowin 'run.tcl' 2>&1 | Tee-Object -FilePath 'gowin.log'
    if ($LASTEXITCODE -or !(Select-String -Path 'gowin.log' -Pattern 'Bitstream generation completed' -Quiet)) {
        throw 'Gowin build failed'
    }
    $netlist = Join-Path $out 'impl/pnr/murax_jtag.vo'
    if (!(Test-Path -LiteralPath $netlist)) { throw 'Post-PnR netlist missing' }
    $netlistText = [IO.File]::ReadAllText($netlist)
    if ($netlistText.Contains('`pragma protect') -or !$netlistText.Contains('module murax_tangnano4k_jtag')) { throw 'Invalid or encrypted netlist' }
    $netlistDir = Join-Path $out 'netlist'
    New-Item -ItemType Directory -Force $netlistDir | Out-Null
    Copy-Item -LiteralPath $netlist -Destination (Join-Path $netlistDir 'murax_jtag_post_pnr.v') -Force
} finally { Pop-Location }
