param(
    [string]$Image = (Join-Path $PSScriptRoot 'firmware/dhrystone_50000.bin'),
    [string]$Python = 'python',
    [int]$Channel = 0,
    [string]$Ftd2xx = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/Programmer/bin/ftd2xx.dll"
)
$ErrorActionPreference = 'Stop'
$loader = Join-Path $PSScriptRoot 'tools/jtag_port/host/murax_jtag_load.py'
if (!(Test-Path -LiteralPath $Image -PathType Leaf)) { throw "Image not found: $Image" }
& $Python '-B' $loader $Image --memory-bytes 12288 --channel $Channel --ftd2xx $Ftd2xx --log (Join-Path $PSScriptRoot 'logs/dhrystone_load.log')
if ($LASTEXITCODE -ne 0) { throw "RAM download failed (exit $LASTEXITCODE)" }
