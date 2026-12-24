# Compatibility entry point for the full native migration. The archived
# V4.8.19 reproduction script (regenerate.ps1) is intentionally unchanged.
param(
    [string]$Java='D:/toolsBig/java17/jdk-17.0.21.1+2/bin/java.exe',
    [string]$Launcher='D:/toolsBig/sbt-launch-1.6.0.jar',
    [string]$OutputDirectory='build/v4819_spinal_full'
)
& "$PSScriptRoot/../release_v4820/generate.ps1" -Java $Java -Launcher $Launcher -OutputDirectory $OutputDirectory
