# Run from the matching version commit. Version selects the output directory.
param(
    [Parameter(Mandatory)][ValidateSet('5.0.1','5.0.2','5.0.3','5.0.4','5.0.5','5.0.6','5.0.7','5.0.8','5.0.10','5.0.11','5.0.12','5.0.13','5.0.14','5.0.15','5.0.16','5.0.17','5.0.18','5.0.19','5.0.20','5.0.21','5.0.22')][string]$Version,
    [string]$Gowin = $env:GOWIN_SH,
    [ValidateSet(0,1)][int]$DspOutputReg = 1,
    [ValidateSet(0,1,3)][int]$SocDsp = 0,
    [ValidateSet(0,1)][int]$BoundsCheck = 0
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
$number = $Version.Replace('.','')
$suffix = if ($DspOutputReg -eq 0) { "_ext" } else { "" }
if ($SocDsp -ne 3) { $suffix += "_socdsp$SocDsp" }
if ($BoundsCheck) { $suffix += "_bounds" }
$out = "$root/build/v${number}${suffix}_soc"
if (Test-Path "$out/impl") { throw "Build already exists: $out" }
New-Item -ItemType Directory -Force $out | Out-Null
$source = "$root/src/v4835"
Copy-Item "$source/rtl","$source/firmware","$root/src/v4819/gw_jtag.v","$root/script/release_v4844/MuraxV4.8.44.gprj","$root/script/release_v4844/build_gowin.tcl" -Destination $out -Recurse -Force
Copy-Item "$root/src/v4839/rtl/murax_tangnano4k_jtag.sdc" "$out/rtl/" -Force
if ($BoundsCheck) {
    $top = Join-Path $out 'rtl/top.v'
    $sourceText = [IO.File]::ReadAllText($top)
    $updated = $sourceText.Replace('localparam BOUNDS_CHECK = 0;', 'localparam BOUNDS_CHECK = 1;')
    if ($updated -eq $sourceText) { throw 'Missing board bounds configuration' }
    [IO.File]::WriteAllText($top, $updated)
}
if ($Version -in '5.0.19','5.0.20','5.0.21','5.0.22') {
    # Route 2 improves slack at the same placed CLS count.
    $tcl = Join-Path $out 'build_gowin.tcl'
    (Get-Content -LiteralPath $tcl) -replace 'set_option -route_option 1', 'set_option -route_option 2' |
        Set-Content -LiteralPath $tcl -Encoding ascii
}
& "$root/script/release_v4844/generate.ps1" -OutputDirectory $out -DspOutputReg $DspOutputReg -SocDsp $SocDsp -BoundsCheck $BoundsCheck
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
