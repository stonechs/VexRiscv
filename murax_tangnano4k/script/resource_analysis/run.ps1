param(
    [switch]$SkipGenerate,
    [string[]]$Variants = @('baseline', 'rv32e', 'no_shift', 'barrel', 'bypass', 'early_branch')
)

$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$upstream = Join-Path (Split-Path $projectRoot -Parent) 'upstream'
$analysis = Join-Path $projectRoot 'build/resource_analysis'
$javaHome = 'C:/Program Files/Eclipse Adoptium/jdk-17.0.21.10002-hotspot'
$java = Join-Path $javaHome 'bin/java.exe'
$launcher = Join-Path $projectRoot 'build/sbt-launch-1.6.0.jar'
$gowin = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe'
$env:JAVA_HOME = $javaHome
foreach ($required in @($java, $launcher, $gowin, $upstream)) {
    if (!(Test-Path -LiteralPath $required)) { throw "Missing $required" }
}
if (!$SkipGenerate) {
    $source = $PSScriptRoot.Replace('\', '/')
    $out = $analysis.Replace('\', '/')
    Push-Location $upstream
    try {
        & $java '-Dsbt.supershell=false' '-Dsbt.log.noformat=true' '-jar' $launcher "set Compile / unmanagedSourceDirectories += file(`"$source`")" "runMain vexriscv.demo.GenerateResourceVariants $out"
        if ($LASTEXITCODE -ne 0) { throw 'RTL generation failed' }
    } finally { Pop-Location }
}

foreach ($variant in $Variants) {
    $dir = Join-Path $analysis $variant
    $rtl = Join-Path $dir 'generated/Murax.v'
    if (!(Test-Path -LiteralPath $rtl)) { throw "Missing $rtl" }
    $rtlText = [IO.File]::ReadAllText($rtl)
    if (!$rtlText.Contains('`define SYNTHESIS')) {
        [IO.File]::WriteAllText($rtl, '`define SYNTHESIS' + [Environment]::NewLine + $rtlText, [Text.UTF8Encoding]::new($false))
    }
    foreach ($bin in Get-ChildItem -LiteralPath (Join-Path $dir 'generated') -Filter 'Murax.v_*.bin' -File) {
        Copy-Item -LiteralPath $bin.FullName -Destination $dir -Force
    }
    $project = @'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE gowin-fpga-project>
<Project>
    <Template>FPGA</Template>
    <Version>5</Version>
    <Device name="GW1NSR-4C" pn="GW1NSR-LV4CQN48PC6/I5">gw1nsr4c-000</Device>
    <FileList>
        <File path="../../../src/murax_tangnano4k.v" type="file.verilog" enable="1"/>
        <File path="generated/Murax.v" type="file.verilog" enable="1"/>
    </FileList>
</Project>
'@
    [IO.File]::WriteAllText((Join-Path $dir 'analysis.gprj'), $project, [Text.UTF8Encoding]::new($false))
    $tcl = "open_project analysis.gprj`nset_option -verilog_std sysv2017`nset_option -top_module murax_tangnano4k`nrun syn`nexit`n"
    [IO.File]::WriteAllText((Join-Path $dir 'analysis.tcl'), $tcl, [Text.UTF8Encoding]::new($false))
    Push-Location $dir
    try {
        & $gowin 'analysis.tcl' 2>&1 | Tee-Object -FilePath 'gowin.log'
        if ($LASTEXITCODE -ne 0) { throw "Gowin synthesis failed for $variant" }
    } finally { Pop-Location }
}
