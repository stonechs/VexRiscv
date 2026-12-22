$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
$experiments = & "$root/script/resolve_experiments_root.ps1" -ProjectRoot $root
$out = Join-Path $experiments 'v461-mul-ex'
$oldMul = $env:VEX_MUL_EX
$oldSbt = $env:VEX_SBT_DIRECTORY
try {
    $env:VEX_MUL_EX = '1'
    $env:VEX_SBT_DIRECTORY = "$out/sbt"
    & "$PSScriptRoot/build.ps1" -HardwareOnly -OutputDirectory "$out/soc"
    if ($LASTEXITCODE) { throw 'EX multiplier build failed' }
} finally {
    $env:VEX_MUL_EX = $oldMul
    $env:VEX_SBT_DIRECTORY = $oldSbt
}
