param(
    [string]$Programmer = "$env:LOCALAPPDATA/Programs/GowinEdu/Gowin_V1.9.11.03_Education_x64/Programmer/bin/programmer_cli.exe",
    [int]$Channel = 0,
    [int]$Location = -1,
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
if ($Channel -lt 0 -or $Channel -gt 1) { throw 'Channel must be 0 or 1' }
if (!(Test-Path -LiteralPath $Programmer -PathType Leaf)) { throw "Programmer not found: $Programmer" }
$bitstream = Join-Path $PSScriptRoot 'MuraxV4.8.48.fs'
if (!(Test-Path -LiteralPath $bitstream -PathType Leaf)) { throw "Missing $bitstream" }
if ($Location -lt 0) {
    $scan = (& $Programmer --scan-cables F 2>&1 | Out-String)
    $match = [regex]::Match($scan, "USB Debugger A/$Channel/(\d+)/")
    if (!$match.Success) { throw "USB Debugger channel $Channel not found. Scan output: $scan" }
    $Location = [int]$match.Groups[1].Value
}
$operation = if ($CheckOnly) { '0' } else { '4' }
$arguments = @('--device', 'GW1NSR-4C', '--operation_index', $operation,
    '--cable', 'USB Debugger A', '--channel', "$Channel", '--location', "$Location")
if (!$CheckOnly) { $arguments += @('--fsFile', $bitstream) }
$result = (& $Programmer @arguments 2>&1 | Out-String)
$exitCode = $LASTEXITCODE
Write-Output $result
if ($exitCode -ne 0 -or $result -match '(?i)\b(error|failed|failure)\b' -or
    $result -notmatch 'Finished\.' -or $result -notmatch '0x0100981B') {
    throw "Gowin operation failed (exit $exitCode)"
}
if (!$CheckOnly -and ($result -notmatch 'SRAM Program and Verify' -or $result -notmatch 'Verify success')) {
    throw 'SRAM verification was not confirmed'
}
