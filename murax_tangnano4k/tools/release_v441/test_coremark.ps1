param([switch]$SkipFirmwareBuild)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
& "$PSScriptRoot/../experiment_static_load/test_coremark.ps1" -RtlDirectory "$root/build/v441_soc/generated" -SkipFirmwareBuild:$SkipFirmwareBuild
if ($LASTEXITCODE) { throw 'V4.4.1 CoreMark failed' }
