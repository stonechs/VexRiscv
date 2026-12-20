param(
    [Parameter(Mandatory)][ValidateSet('baseline','bypass','carry','branch','loader','pcadd','four','all','pcaddcarry')][string]$Study,
    [switch]$GenerateOnly,
    [switch]$CoreMark
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$previous = $env:VEX_RESOURCE_STUDY
try {
    $env:VEX_RESOURCE_STUDY = switch ($Study) {
        'baseline' { 'none' }
        'pcaddcarry' { 'pcadd,carry' }
        'four' { 'carry,branch,loader,pcadd' }
        'all' { 'bypass,carry,branch,loader,pcadd' }
        default { $Study }
    }
    & "$PSScriptRoot/../experiment_flat_iram_pc/build.ps1" -GenerateOnly:$GenerateOnly
    if ($LASTEXITCODE) { throw "Build failed for $Study" }
    if ($CoreMark) {
        & "$PSScriptRoot/../experiment_static_load/test_coremark.ps1" -RtlDirectory "$root/build/v31_soc/generated" -SkipFirmwareBuild
        if ($LASTEXITCODE) { throw "CoreMark failed for $Study" }
    }
} finally {
    $env:VEX_RESOURCE_STUDY = $previous
}
