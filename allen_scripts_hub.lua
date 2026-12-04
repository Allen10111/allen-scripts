-- Allen Scripts Hub: protected distribution managed by Luarmor.
-- Set script_key to your own customer license before executing this loader.
local run,err=loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/6a546618cd1147747fe1620c89ad4e4a.lua"))
assert(run,err)
local hub=run()
if game.GameId==7008097940 and type(hub)=="table" and not hub.Destroyed then
    local ok,message=pcall(function()
        local code=game:HttpGet("https://raw.githubusercontent.com/Allen10111/allen-scripts/main/ui/ink_target_dash.lua")
        if hub.Destroyed then return end
        local factory,compileError=loadstring(code,"AllenScripts/TargetDashInterface")
        assert(factory,compileError)
        local attach=factory()
        attach(hub)
    end)
    if not ok then warn("[Allen Scripts] Dash + Attack: "..tostring(message)) end
end
return hub
