param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previousStudy = $env:VEX_RESOURCE_STUDY
$previousRelease = $env:VEX_RELEASE_V42
$previousCpu = $env:VEX_CPU_STUDY
try {
    $env:VEX_CPU_STUDY = 'none'
    $env:VEX_RESOURCE_STUDY = 'pcadd,carry'
    $env:VEX_RELEASE_V42 = '1'
    & "$PSScriptRoot/../experiment_flat_iram_pc/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.2 build failed' }
} finally {
    $env:VEX_RESOURCE_STUDY = $previousStudy
    $env:VEX_RELEASE_V42 = $previousRelease
    $env:VEX_CPU_STUDY = $previousCpu
}
