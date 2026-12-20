param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$previous = $env:VEX_RELEASE_V445
try {
    $env:VEX_RELEASE_V445 = '1'
    & "$PSScriptRoot/../release_v444/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.4.5 build failed' }
} finally { $env:VEX_RELEASE_V445 = $previous }
