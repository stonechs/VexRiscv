param(
    [switch]$GenerateOnly,
    [string]$Upstream = '',
    [string]$SbtLauncher = ''
)
$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../experiment_static_load/build.ps1" -TimingDecision -BusLoaderGuard @PSBoundParameters
if ($LASTEXITCODE) { throw 'V3.1 build failed' }
