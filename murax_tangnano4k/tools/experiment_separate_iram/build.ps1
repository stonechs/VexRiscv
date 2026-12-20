param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../experiment_serial_hits/build.ps1" -GenerateOnly:$GenerateOnly
if ($LASTEXITCODE) { throw 'Separate instruction RAM ports build failed' }
