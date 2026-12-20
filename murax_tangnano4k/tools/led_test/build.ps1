$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$dir = Join-Path $root 'build/led_test'
$gowin = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe'
$rtl = Join-Path $root 'build/generated/Murax.v'
foreach ($required in @($gowin, $rtl)) {
    if (!(Test-Path -LiteralPath $required)) { throw "Missing $required" }
}
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Copy-Item -LiteralPath $rtl -Destination (Join-Path $dir 'Murax.v') -Force
& python (Join-Path $PSScriptRoot 'build_image.py') $dir
if ($LASTEXITCODE -ne 0) { throw 'Image generation failed' }
$project = @'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE gowin-fpga-project>
<Project>
<Template>FPGA</Template><Version>5</Version>
<Device name="GW1NSR-4C" pn="GW1NSR-LV4CQN48PC6/I5">gw1nsr4c-000</Device>
<FileList>
<File path="../../src/murax_tangnano4k.v" type="file.verilog" enable="1"/>
<File path="Murax.v" type="file.verilog" enable="1"/>
<File path="../../src/murax_tangnano4k.cst" type="file.cst" enable="1"/>
<File path="../../src/murax_tangnano4k.sdc" type="file.sdc" enable="1"/>
</FileList></Project>
'@
$tcl = "open_project led_test.gprj`nset_option -verilog_std sysv2017`nset_option -top_module murax_tangnano4k`nrun all`nexit`n"
[IO.File]::WriteAllText((Join-Path $dir 'led_test.gprj'), $project, [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Join-Path $dir 'led_test.tcl'), $tcl, [Text.UTF8Encoding]::new($false))
Push-Location $dir
try {
    & $gowin 'led_test.tcl' 2>&1 | Tee-Object -FilePath 'gowin_build.log'
    if ($LASTEXITCODE -ne 0 -or !(Select-String -Path 'gowin_build.log' -Pattern 'Bitstream generation completed' -Quiet)) {
        throw 'Gowin build failed'
    }
} finally { Pop-Location }
