param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../release_v445/build.ps1" -GenerateOnly:$GenerateOnly
if ($LASTEXITCODE) { throw 'V4.5 build failed' }