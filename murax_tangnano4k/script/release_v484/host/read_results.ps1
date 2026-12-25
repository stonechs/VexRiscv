param(
    [string]$Python = 'python',
    [int]$Channel = 0,
    [string]$Ftd2xx = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/Programmer/bin/ftd2xx.dll",
    [switch]$Resume
)
$ErrorActionPreference = 'Stop'
$reader = Join-Path $PSScriptRoot 'tools/jtag_port/host/murax_read_results.py'
if (!(Test-Path -LiteralPath $reader)) {
    $reader = Join-Path $PSScriptRoot '../jtag_port/host/murax_read_results.py'
}
$options = @('-B', $reader, '--channel', $Channel, '--ftd2xx', $Ftd2xx)
if ($Resume) { $options += '--resume' }
& $Python @options
if ($LASTEXITCODE -ne 0) { throw "Result read failed (exit $LASTEXITCODE)" }
