param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_FETCH_MUX_STYLE
try {
    $env:VEX_FETCH_MUX_STYLE = 'flat'
    & "$PSScriptRoot/../experiment_separate_iram/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'Flat PC build failed' }
} finally {
    $env:VEX_FETCH_MUX_STYLE = $previous
}
