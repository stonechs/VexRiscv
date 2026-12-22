param(
    [Parameter(Mandatory)][string]$SourceProject,
    [ValidatePattern('^[a-zA-Z0-9_]+$')][string]$Label = 'ras1',
    [ValidateSet('0','1','2')][string[]]$Options = @('0','1','2')
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$build = (Resolve-Path (Join-Path $root 'build')).Path
$source = (Resolve-Path -LiteralPath $SourceProject).Path
if ((Split-Path $source -Parent) -ne $build) { throw 'Source must be a direct child of build' }
$gowin = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/IDE/bin/gw_sh.exe'
$baseTcl = [IO.File]::ReadAllText((Join-Path $source 'run.tcl'))
if (!$baseTcl.Contains('run all')) { throw 'Unexpected source Tcl' }
foreach ($option in $Options) {
    $out = Join-Path $build "place_sweep_${Label}_$option"
    if (Test-Path -LiteralPath $out) { throw "Output exists: $out" }
    New-Item -ItemType Directory -Path $out | Out-Null
    foreach ($name in @('generated','gw_jtag.v','murax_jtag.gprj')) {
        Copy-Item -LiteralPath (Join-Path $source $name) -Destination $out -Recurse
    }
    Get-ChildItem -LiteralPath $source -Filter '*.bin' -File | Copy-Item -Destination $out
    $tcl = $baseTcl.Replace('run all', "set_option -place_option $option`nrun all")
    [IO.File]::WriteAllText((Join-Path $out 'run.tcl'), $tcl, [Text.UTF8Encoding]::new($false))
    Push-Location $out
    try {
        & $gowin 'run.tcl' 2>&1 | Tee-Object -FilePath 'gowin.log'
        if ($LASTEXITCODE -ne 0 -or !(Select-String -Path 'gowin.log' -Pattern 'Bitstream generation completed' -Quiet)) {
            throw "Placement option $option failed"
        }
    } finally { Pop-Location }
}
