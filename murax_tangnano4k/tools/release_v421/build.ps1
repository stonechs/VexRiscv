param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previousStudy = $env:VEX_RESOURCE_STUDY
$previousCpu = $env:VEX_CPU_STUDY
$previousRelease = $env:VEX_RELEASE_V421
try {
    $env:VEX_RESOURCE_STUDY = 'pcadd,carry'
    $env:VEX_CPU_STUDY = 'bypass'
    $env:VEX_RELEASE_V421 = '1'
    & "$PSScriptRoot/../experiment_flat_iram_pc/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.2.1 build failed' }
} finally {
    $env:VEX_RESOURCE_STUDY = $previousStudy
    $env:VEX_CPU_STUDY = $previousCpu
    $env:VEX_RELEASE_V421 = $previousRelease
}
