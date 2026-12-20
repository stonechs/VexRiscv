param([switch]$SkipFirmwareBuild)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
& "$PSScriptRoot/../experiment_static_load/test_coremark.ps1" -RtlDirectory "$root/build/v43_user2_sys_soc/generated" -SkipFirmwareBuild:$SkipFirmwareBuild
if ($LASTEXITCODE) { throw 'V4.3.1 CoreMark failed' }
