$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
function Read-Source($path) {
    return [IO.File]::ReadAllText((Join-Path $root $path)).Replace("`r`n", "`n")
}
$backend = Read-Source 'allen_scripts_backend.lua'
if ($backend.Contains('features=inkFeatures')) { throw 'Ink Game is still restricted to Auto Dash' }
foreach ($id in @('dodge','dalgonaauto','glassreveal','staresp','inkqte','inktug')) {
    if (-not $backend.Contains('Id="' + $id + '"')) { throw "Restored feature missing: $id" }
}
if (-not $backend.Contains('while not hub.Destroyed and not hub.Interface do')) {
    throw 'Legacy layout worker must stop after interface attachment'
}
foreach ($file in @('allen_scripts_runtime.lua','allen_scripts_backend.lua','ui/allen_gui2222_adapter.lua')) {
    $text = Read-Source $file
    if (-not $text.Contains('ui/rayfield_allen.lua')) { throw "Rayfield loader missing: $file" }
    if ($text.Contains('loadstring(SOURCES.AllenInterface')) { throw "Legacy factory still executes: $file" }
    if ($text -notmatch 'if not supported then\s+local ok,result=pcall\(function\(\)\s+local code=game:HttpGet\("https://raw.githubusercontent.com/Allen10111/allen-scripts/main/ui/universal_tab.lua') {
        throw "Universal must remain unsupported-only: $file"
    }
}
foreach ($file in @('ui/dedicated_game_interface.lua','games/fearless_contract.lua')) {
    if (-not (Read-Source $file).Contains('ui/rayfield_allen.lua')) {
        throw "Dedicated route not migrated: $file"
    }
}
foreach ($file in @('allen_scripts_runtime.lua','allen_scripts_backend.lua',
    'ui/allen_gui2222_adapter.lua','ui/dedicated_game_interface.lua','ui/fearless_contract_interface.lua')) {
    if ((Read-Source $file) -match 'script_users|ScriptUsers|Script Users|presence_config') {
        throw "Presence integration returned: $file"
    }
}
Write-Output 'PASS: restored Ink features, Rayfield routes, legacy worker stop, Universal scope, and no presence integration.'
foreach ($path in @('services/presence/worker.mjs','services/presence/core.mjs',
    'services/presence/core.test.mjs','services/presence/wrangler.jsonc',
    'services/presence/README.md','ui/script_users.lua','ui/presence_config.lua')) {
    if (Test-Path (Join-Path $root $path)) { throw "Retired presence file remains: $path" }
}
Write-Output 'PASS: retired presence service and UI files removed.'
foreach ($file in @('allen_scripts_backend.lua','allen_scripts_runtime.lua','ui/allen_gui2222_adapter.lua')) {
    if ((Read-Source $file) -match 'RLGL|inkrlgl|inkinjuries|RemoveInjuries|RedLightGreenLight|Red Light') {
        throw "Retired round integration remains: $file"
    }
}
foreach ($path in @('ink_red_light_green_light.lua','ink_remove_injuries.lua')) {
    if (Test-Path (Join-Path $root $path)) { throw "Retired round file remains: $path" }
}
Write-Output 'PASS: retired round features, page, bundled code, runtime replacements, and standalone files removed.'
