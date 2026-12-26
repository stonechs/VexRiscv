param(
    [string]$Java='D:/toolsBig/java17/jdk-17.0.21.1+2/bin/java.exe',
    [string]$Launcher='D:/toolsBig/sbt-launch-1.6.0.jar',
    [string]$Upstream="$PSScriptRoot/../../../upstream",
    [string]$OutputDirectory='build/v4850_soc',
    [ValidateRange(6,32)][int]$PcWidth=13,
    [switch]$DebugBranchAlignment,
    [switch]$CheckBounds,
    [switch]$SkipLoaderAlignmentCheck,
    [switch]$DisableDataAddressDecode,
    [ValidateSet('RAM','GPIO','TIMER')][string]$FixedDataTarget='RAM',
    [switch]$CheckArithmeticOverflow
)
$ErrorActionPreference='Stop'
$root=(Resolve-Path "$PSScriptRoot/../..").Path
$work=Join-Path $root 'build/v4850_sbt'
if ([IO.Path]::IsPathRooted($OutputDirectory)) { $out=$OutputDirectory }
else { $out=Join-Path $root $OutputDirectory }
New-Item -ItemType Directory -Force "$work/project",$out | Out-Null
$areaRevision='1dc4aa3cc9df563e29e8781d2e4fdfccd7fa6db5'
& git -C $root archive --format=zip "--output=$work/area.zip" $areaRevision src/area/scala
if ($LASTEXITCODE) { throw "Need V4.8.50 area commit $areaRevision" }
[IO.Compression.ZipFile]::ExtractToDirectory("$work/area.zip","$work/area-$areaRevision",$true)
$env:VEX_AREA_4850="$work/area-$areaRevision/src/area/scala"
# Use only the pinned upstream Scala tree. A developer's local experiments
# in the sibling checkout must not silently change the release configuration.
$revision='baf7dc82f855eddaf5b0a20a6802c526f127e38a'
$env:VEX_UPSTREAM="$work/upstream-$revision"
if (!(Test-Path "$Upstream/.git")) { $Upstream=$root }
& git -C $Upstream archive --format=zip "--output=$work/upstream.zip" $revision build.sbt project/build.properties src/main/scala
if ($LASTEXITCODE) { throw "Need SpinalHDL/VexRiscv commit $revision in -Upstream (default ../upstream)" }
[IO.Compression.ZipFile]::ExtractToDirectory("$work/upstream.zip",$env:VEX_UPSTREAM,$true)
Copy-Item "$env:VEX_UPSTREAM/build.sbt" "$work/build.sbt" -Force
Copy-Item "$env:VEX_UPSTREAM/project/build.properties" "$work/project/build.properties" -Force
Copy-Item "$PSScriptRoot/area.sbt" "$work/area.sbt" -Force
$env:VEX_BOOT_HEX="$root/script/release_v442/boot.hex"
$env:VEX_OUT=(Resolve-Path $out).Path.Replace('\','/')
Push-Location $work
try {
    & $Java '-Dsbt.override.build.repos=true' "-Dsbt.repository.config=$root/script/release_v4819/spinal/repositories" '-Dsbt.supershell=false' '-Dsbt.log.noformat=true' '-jar' $Launcher "runMain vexriscv.demo.GenerateArea $PcWidth $($DebugBranchAlignment.IsPresent) $($CheckBounds.IsPresent) $(!$SkipLoaderAlignmentCheck.IsPresent) $(!$DisableDataAddressDecode.IsPresent) $FixedDataTarget $($CheckArithmeticOverflow.IsPresent)"
    if ($LASTEXITCODE) { throw 'Full SpinalHDL CPU generation failed' }
} finally { Pop-Location }
