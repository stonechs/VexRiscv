param([switch]$GenerateOnly)
$ErrorActionPreference = 'Stop'
$names = @('VEX_RELEASE_V44')
$previous = @{}
foreach ($name in $names) { $previous[$name] = [Environment]::GetEnvironmentVariable($name, 'Process') }
try {
    $env:VEX_RELEASE_V44 = '1'
    & "$PSScriptRoot/../release_v431/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw 'V4.4 build failed' }
} finally {
    foreach ($name in $names) { [Environment]::SetEnvironmentVariable($name, $previous[$name], 'Process') }
}
