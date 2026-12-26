# Run from the matching version commit. Version selects the output directory.
param(
    [Parameter(Mandatory)][ValidateSet('5.0.1','5.0.2','5.0.3','5.0.4','5.0.5','5.0.6','5.0.7','5.0.8','5.0.9')][string]$Version,
    [string]$Gowin = $env:GOWIN_SH,
    [ValidateSet(0,1)][int]$DspOutputReg = 1,
    [switch]$Rv32e
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
$number = $Version.Replace('.','')
$suffix = if ($DspOutputReg -eq 0) { "_ext" } else { "" }
if ($Rv32e) { $suffix += "_e" }
$out = "$root/build/v${number}${suffix}_soc"
if (Test-Path "$out/impl") { throw "Build already exists: $out" }
New-Item -ItemType Directory -Force $out | Out-Null
$source = "$root/src/v4835"
Copy-Item "$source/rtl","$root/src/v4819/gw_jtag.v","$root/script/release_v4844/MuraxV4.8.44.gprj","$root/script/release_v4844/build_gowin.tcl" -Destination $out -Recurse -Force
if ($Rv32e) {
    & "$PSScriptRoot/build_e_firmware.ps1" -OutputDirectory "$out/firmware"
} else {
    Copy-Item "$source/firmware" -Destination $out -Recurse -Force
}
Copy-Item "$root/src/v4839/rtl/murax_tangnano4k_jtag.sdc" "$out/rtl/" -Force
& "$root/script/release_v4844/generate.ps1" -OutputDirectory $out -DspOutputReg $DspOutputReg -Rv32e:$Rv32e
if (!$Gowin) {
    $Gowin = @("$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe",
        'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe',
        (Get-Command gw_sh.exe -ErrorAction SilentlyContinue).Source) |
        Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
}
if (!$Gowin) { throw 'Set GOWIN_SH to gw_sh.exe' }
Push-Location $out
try {
    & $Gowin build_gowin.tcl 2>&1 | Tee-Object -FilePath gowin.log
    if ($LASTEXITCODE -or !(Select-String -LiteralPath gowin.log -Pattern 'Bitstream generation completed' -Quiet) -or
        !(Test-Path impl/pnr/MuraxV4.fs)) { throw 'Gowin build failed' }
} finally { Pop-Location }
