-- Built by Olivia — https://discord.gg/ojailbreaks
-- Allen Scripts Hub / Fearless Contract entry point. All gameplay features start OFF.
assert(game.GameId == 10768266283, "Open Fearless Contract first")
-- Keep the interface and controller API on one release revision.
local root = "https://raw.githubusercontent.com/Allen10111/allen-scripts/560b710807c8f83d33f595a0b459ac48bf476ca2/"
local uiRoot = "https://raw.githubusercontent.com/Allen10111/allen-scripts/main/"
local function loadModule(path)
    local url = path:sub(1, 3) == "ui/" and uiRoot .. path .. "?build=rayfield1&t=" .. tostring(os.time()) or root .. path
    local source = game:HttpGet(url)
    return assert(loadstring(source, "AllenScripts/" .. path))()
end
local env = type(getgenv) == "function" and getgenv() or _G
local old = env.__ALLEN_GENERAL_HUB
if old and type(old.Destroy) == "function" then old:Destroy() end
local engine = loadModule("fearless_contract.lua")
local library = loadModule("ui/rayfield_allen.lua")()
library.Folder = "AllenScriptsUI"
local app = engine.Create()
app.Schema = engine.Schema
local ok, err = pcall(function() loadModule("ui/fearless_contract_interface.lua")(app, library, uiRoot) end)
if not ok then app:Destroy(); library:Unload(); error(err, 0) end
env.__ALLEN_GENERAL_HUB = app
print("[Allen Scripts Hub] Fearless Contract loaded; features start OFF.")
return app
