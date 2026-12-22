$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
$experiments = & "$root/script/resolve_experiments_root.ps1" -ProjectRoot $root
$out = Join-Path $experiments 'v461-target14'
$oldWidth = $env:VEX_TARGET_WIDTH
$oldSbt = $env:VEX_SBT_DIRECTORY
try {
    $env:VEX_TARGET_WIDTH = '14'
    $env:VEX_SBT_DIRECTORY = "$out/sbt"
    $out = "$out/soc"
    try {
        & "$PSScriptRoot/build.ps1" -HardwareOnly -OutputDirectory $out
    } catch {
        if (!(Test-Path "$out/gowin.log") -or !(Select-String "$out/gowin.log" -Pattern 'CT1135' -Quiet)) { throw }
        & python -B "$PSScriptRoot/filter_target_constraints.py" $out
        if ($LASTEXITCODE) { throw 'Constraint filtering failed' }
        Push-Location $out
        try {
            & 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe' run.tcl 2>&1 | Tee-Object -FilePath gowin_retry.log
            if ($LASTEXITCODE -or !(Select-String gowin_retry.log -Pattern 'Bitstream generation completed' -Quiet)) { throw '14-bit target routing failed' }
        } finally { Pop-Location }
    }
} finally {
    $env:VEX_TARGET_WIDTH = $oldWidth
    $env:VEX_SBT_DIRECTORY = $oldSbt
}
