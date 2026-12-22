$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path
$oldMul = $env:VEX_MUL_EX
$oldSbt = $env:VEX_SBT_DIRECTORY
try {
    $env:VEX_MUL_EX = '1'
    $env:VEX_SBT_DIRECTORY = "$root/build/v461_mul_ex_sbt"
    & "$PSScriptRoot/build.ps1" -HardwareOnly -OutputDirectory "$root/build/v461_mul_ex_soc"
    if ($LASTEXITCODE) { throw 'EX multiplier build failed' }
} finally {
    $env:VEX_MUL_EX = $oldMul
    $env:VEX_SBT_DIRECTORY = $oldSbt
}
