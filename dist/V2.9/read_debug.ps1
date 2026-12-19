param(
    [int]$Count = 3,
    [string]$Python = 'python',
    [int]$Channel = 0,
    [string]$Ftd2xx = 'C:/Gowin/Gowin_V1.9.11.03_Education_x64/Programmer/bin/ftd2xx.dll'
)
$ErrorActionPreference = 'Stop'
$debug = Join-Path $PSScriptRoot 'tools/jtag_port/host/murax_jtag_debug.py'
& $Python '-B' $debug --count $Count --channel $Channel --ftd2xx $Ftd2xx
if ($LASTEXITCODE -ne 0) { throw "Debug read failed (exit $LASTEXITCODE)" }
