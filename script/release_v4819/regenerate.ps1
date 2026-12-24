param([string]$Java='D:/toolsBig/java17/jdk-17.0.21.1+2/bin/java.exe',[string]$Launcher='D:/toolsBig/sbt-launch-1.6.0.jar')
$ErrorActionPreference='Stop'
$root=(Resolve-Path "$PSScriptRoot/../..").Path
$work=Join-Path $root 'build/v4819_spinal'
New-Item -ItemType Directory -Force -Path $work | Out-Null
Get-ChildItem -LiteralPath "$PSScriptRoot/spinal" | Copy-Item -Destination $work -Force -Recurse
Push-Location $work
try {
    & $Java '-Dsbt.override.build.repos=true' "-Dsbt.repository.config=$work/repositories" '-Dsbt.supershell=false' '-Dsbt.log.noformat=true' '-jar' $Launcher 'runMain GenerateExMulShift'
    if ($LASTEXITCODE) { throw 'SpinalHDL generation failed' }
} finally { Pop-Location }

& python -B "$PSScriptRoot/integrate.py" $work
if ($LASTEXITCODE) { throw 'Failed to reproduce V4.8.19' }
