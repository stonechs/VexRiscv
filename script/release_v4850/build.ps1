param([switch]$GenerateOnly, [switch]$CheckBounds, [switch]$SkipLoaderAlignmentCheck,
      [switch]$DisableDataAddressDecode, [ValidateSet('RAM','GPIO','TIMER')][string]$FixedDataTarget='RAM',
      [switch]$CheckArithmeticOverflow, [string]$OutputDirectory='', [string]$Gowin=$env:GOWIN_SH)
$ErrorActionPreference='Stop'
$root=(Resolve-Path "$PSScriptRoot/../..").Path
if (!$OutputDirectory) { $OutputDirectory='build/v4850_soc' }
if ([IO.Path]::IsPathRooted($OutputDirectory)) { $out=$OutputDirectory }
else { $out=Join-Path $root $OutputDirectory }
$source = "$root/src/v4835"
New-Item -ItemType Directory -Force $out | Out-Null
Copy-Item "$root/src/v4850/rtl","$source/firmware","$root/src/v4819/gw_jtag.v","$PSScriptRoot/MuraxV4.8.50.gprj","$PSScriptRoot/build_gowin.tcl" -Destination $out -Recurse -Force
# Keep the V4.8.35 board and firmware, overriding only the timing constraints.
Copy-Item "$PSScriptRoot/murax_tangnano4k_jtag.sdc" "$out/rtl/" -Force
if ($CheckBounds) {
    $top = Get-Content "$out/rtl/top.v" -Raw
    [IO.File]::WriteAllText("$out/rtl/top.v", $top.Replace("parameter CHECK_BOUNDS = 0", "parameter CHECK_BOUNDS = 1"))
}
if ($SkipLoaderAlignmentCheck) {
    $top = Get-Content "$out/rtl/top.v" -Raw
    [IO.File]::WriteAllText("$out/rtl/top.v", $top.Replace("parameter CHECK_ALIGNMENT = 1", "parameter CHECK_ALIGNMENT = 0"))
}
& "$PSScriptRoot/generate.ps1" -OutputDirectory $out -CheckBounds:$CheckBounds -SkipLoaderAlignmentCheck:$SkipLoaderAlignmentCheck -DisableDataAddressDecode:$DisableDataAddressDecode -FixedDataTarget $FixedDataTarget -CheckArithmeticOverflow:$CheckArithmeticOverflow
if ($GenerateOnly) { Write-Output "V4.8.50 project ready in $out"; return }
if (!$Gowin) {
    $version='Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe'
    $Gowin=@("$env:LOCALAPPDATA/Programs/GowinEdu/$version","C:/Gowin/$version",
        (Get-Command gw_sh.exe -ErrorAction SilentlyContinue).Source) |
        Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
}
if (!$Gowin) { throw 'Set GOWIN_SH to the full path of gw_sh.exe' }
Push-Location $out
try {
    & $Gowin build_gowin.tcl 2>&1 | Tee-Object -FilePath gowin.log
    if ($LASTEXITCODE -or !(Select-String -LiteralPath gowin.log -Pattern 'Bitstream generation completed' -Quiet) -or
        !(Test-Path impl/pnr/MuraxV4.fs)) { throw 'V4.8.50 build failed, see gowin.log' }
    $report=Get-Content impl/pnr/MuraxV4_tr_content.html -Raw
    $summary = [regex]::Matches($report, '<td>([^<]+)</td>\s*<td>(Setup|Hold)</td>\s*<td>([-0-9.]+)</td>\s*<td>([0-9]+)</td>')
    if (!$summary.Count) { throw 'Timing summary missing from Gowin report' }
    foreach ($row in $summary) {
        if ([int]$row.Groups[4].Value -gt 0) {
            Write-Warning "$($row.Groups[1].Value) $($row.Groups[2].Value) TNS $($row.Groups[3].Value) ns, $($row.Groups[4].Value) failing endpoints. See the timing report."
        }
    }
} finally { Pop-Location }
