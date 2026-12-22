param([switch]$SkipFirmwareBuild)
$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../experiment_static_load/test_coremark.ps1" @PSBoundParameters
if ($LASTEXITCODE) { throw 'V3.0.1 CoreMark failed' }
