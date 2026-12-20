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
    'M.NativeLayout~=3',
    'if c.ScanAttempts>10 then',
    'self.NextScan=os.clock()+1;self.Context=scan()',
    'elseif not context.AutoSubmitted then',
    'self.ScanAttempts=0',
    'Rework=78,Guard=83',
    'Character=28,Progress=36,Total=37',
    'CloseLighter=66,Rework=79,Guard=false,AutoOnly=true',
    'allowance~=math.ceil(total*.05)',
    'write(context,I.Progress,math.max(u[I.Progress],targetProgress(u)))'
)) {
    if (-not $standalone.Contains($required)) { throw "Missing guard: $required" }
}
$completion = [regex]::Escape('context.AutoSubmitted=true;c.Requests+=1') + '\s*--[^\n]*\n\s*c:SetEnabled\(false\)'
if ($standalone -notmatch $completion) {
    throw 'Completion must stop Auto-complete immediately after submission'
}
if ($standalone -match 'context\.BoundAt[<>]=?\.35') { throw 'Artificial completion delay returned' }
Write-Output 'PASS: source parity, scan limits, immediate submission, reset, and completion stop.'
foreach ($entry in @(
    @('DalgonaLighter','ink_dalgona_lighter.lua'),
    @('DalgonaAntiCrack','ink_dalgona_anticrack.lua')
)) {
    $source = [IO.File]::ReadAllText((Join-Path $root $entry[1])).Replace("`r`n", "`n").Trim()
    $bundled = [regex]::Match($backend, '(?s)' + $entry[0] + '=\[====\[\s*(.*?)\]====\]')
    if (-not $bundled.Success -or $bundled.Groups[1].Value.Trim() -cne $source) {
        throw "Bundled source mismatch: $($entry[0])"
    }
    if (($source -replace '^local MODE="[^"]+"', 'local MODE="auto"') -cne $standalone) {
        throw "Shared manager differs by load order: $($entry[0])"
    }
}
Write-Output 'PASS: all three modes share the corrected layout and identical manager implementation.'
Write-Output 'Static checks only; these do not execute Lua or verify Potassium.'
