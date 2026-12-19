$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$backend = [IO.File]::ReadAllText((Join-Path $root 'allen_scripts_backend.lua')).Replace("`r`n", "`n")
foreach ($entry in @(
    @('SkyFrameScheduler','sky_fighters_frame_scheduler.lua'),
    @('Match','sky_fighters_match.lua'),
    @('SkyDodgeControls','ui/sky_fighters_dodge_controls.lua')
)) {
    $match = [regex]::Match($backend, '(?s)(?:^|\n)' + $entry[0] + '=\[====\[\s*(.*?)\]====\]')
    $source = [IO.File]::ReadAllText((Join-Path $root $entry[1])).Replace("`r`n", "`n").Trim()
    if (-not $match.Success -or $match.Groups[1].Value.Trim() -cne $source) {
        throw "Standalone and bundled sources differ: $($entry[0])"
    }
}
if (-not $backend.Contains('factories[name](mode,factories.SkyPowerThreats,factories.SkyFrameScheduler)')) {
    throw 'Hub must inject its bundled scheduler rather than fetch it at runtime'
}
Write-Output 'PASS: scheduler, Match controller, and dropdown source parity; bundled scheduler injection.'
