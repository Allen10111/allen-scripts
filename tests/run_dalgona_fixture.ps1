param([Parameter(Mandatory=$true)][string]$Luau)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$fixture = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'dalgona_fixture.lua'))
$program = "local run=(function()`n$fixture`nend)()`nrun({`n"
foreach ($mode in @('auto','lighter','anticrack')) {
    $source = [IO.File]::ReadAllText((Join-Path $root "ink_dalgona_$mode.lua"))
    if ($source.Contains(']==========]')) { throw 'Unexpected fixture delimiter' }
    $program += "$mode=[==========[`n$source`n]==========],`n"
}
$program += "})`n"
$directory = Join-Path $env:LOCALAPPDATA 'Temp/opencode'
$path = Join-Path $directory ('dalgona-fixture-' + [guid]::NewGuid().ToString('N') + '.lua')
[IO.File]::WriteAllText($path, $program)
& $Luau $path
if ($LASTEXITCODE -ne 0) { throw "Dalgona fixture failed: $path" }
