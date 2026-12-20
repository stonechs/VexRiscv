param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V422
$previousGroup = $env:VEX_GROUP_STUDY
try {
    $env:VEX_RELEASE_V422 = '1'
    $env:VEX_GROUP_STUDY = 'writeback'
    & "$PSScriptRoot/../release_v421/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.2.2 build failed' }
} finally {
    $env:VEX_RELEASE_V422 = $previous
    $env:VEX_GROUP_STUDY = $previousGroup
}
