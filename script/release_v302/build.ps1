param(
    [switch]$GenerateOnly,
    [string]$Upstream = '',
    [string]$SbtLauncher = ''
)
$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../experiment_static_load/build.ps1" -TimingDecision @PSBoundParameters
if ($LASTEXITCODE) { throw 'V3.0.2 build failed' }
