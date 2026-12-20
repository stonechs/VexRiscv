param([switch]$GenerateOnly)

$ErrorActionPreference = 'Stop'
$previous = $env:VEX_SERIAL_BUS_HITS
try {
    $env:VEX_SERIAL_BUS_HITS = '1'
    & "$PSScriptRoot/../experiment_no_fetch_bounds/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'Serial bus hits build failed' }
} finally {
    $env:VEX_SERIAL_BUS_HITS = $previous
}
