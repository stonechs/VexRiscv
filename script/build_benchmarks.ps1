param(
    [ValidateSet('Clang','Gcc')][string]$CoreMarkCompiler = 'Clang',
    [int[]]$DhrystoneIterations = @(100, 50000)
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
foreach ($count in $DhrystoneIterations) {
    if ($count -lt 1 -or $count -gt 50000) { throw 'Dhrystone iterations must be 1..50000' }
}
$coremark = if ($CoreMarkCompiler -eq 'Clang') { 'build_coremark_clang.ps1' } else { 'build_coremark.ps1' }
& (Join-Path $root "script/release_v293/$coremark")
if ($LASTEXITCODE) { throw 'CoreMark build failed' }
foreach ($count in $DhrystoneIterations) {
    & (Join-Path $root 'tests/dhrystone/build.ps1') -V26 -Iterations $count
    if ($LASTEXITCODE) { throw "Dhrystone build failed: $count" }
}
