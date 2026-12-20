$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$standalone = [IO.File]::ReadAllText((Join-Path $root 'ink_dalgona_auto.lua')).Replace("`r`n", "`n").Trim()
$backend = [IO.File]::ReadAllText((Join-Path $root 'allen_scripts_backend.lua')).Replace("`r`n", "`n")
if ($backend -match 'Id="dalgona(?:lighter|anticrack)"') {
    throw 'Removed Dalgona controls must not return to the hub feature registry'
}
$match = [regex]::Match($backend, '(?s)DalgonaAuto=\[====\[\s*(.*?)\]====\]')
if (-not $match.Success) { throw 'Bundled DalgonaAuto source missing' }
if ($match.Groups[1].Value.Trim() -cne $standalone) {
    throw 'Standalone and bundled Auto-complete sources differ'
}
foreach ($required in @(
    'not M.CompletionOnly',
    'if c.ScanAttempts>10 then',
    'self.NextScan=os.clock()+1;self.Context=scan()',
    'elseif not context.AutoSubmitted then',
    'self.ScanAttempts=0',
    'Progress=36,Total=37,Allowance=38',
    'write(context,I.Progress,math.max(u[I.Progress],target))'
)) {
    if (-not $standalone.Contains($required)) { throw "Missing guard: $required" }
}
$completion = [regex]::Escape('context.AutoSubmitted=true;c.Requests+=1') + '\s*--[^\n]*\n\s*c:SetEnabled\(false\)'
if ($standalone -notmatch $completion) {
    throw 'Completion must stop Auto-complete immediately after submission'
}
if ($standalone -match 'releaseGuard|releaseLighter|CrackFunction|GetRadii|LighterGeneration|BoundAt') {
    throw 'Completion must not depend on removed auxiliary controls or artificial waits'
}
Write-Output 'PASS: completion-only source parity, live layout, scan limits, immediate submission, and stop.'
foreach ($entry in @(
    @('DalgonaLighter','ink_dalgona_lighter.lua'),
    @('DalgonaAntiCrack','ink_dalgona_anticrack.lua')
)) {
    $source = [IO.File]::ReadAllText((Join-Path $root $entry[1])).Replace("`r`n", "`n").Trim()
    $bundled = [regex]::Match($backend, '(?s)' + $entry[0] + '=\[====\[\s*(.*?)\]====\]')
    if (-not $bundled.Success -or $bundled.Groups[1].Value.Trim() -cne $source) {
        throw "Bundled source mismatch: $($entry[0])"
    }
}
Write-Output 'PASS: archived standalone sources match their dormant bundles; no auxiliary hub controls restored.'
Write-Output 'Static checks only; these do not execute Lua or verify Potassium.'
