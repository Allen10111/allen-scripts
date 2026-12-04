-- Allen Scripts Hub: protected distribution managed by Luarmor.
-- Set script_key to your own customer license before executing this loader.
local run,err=loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/6a546618cd1147747fe1620c89ad4e4a.lua"))
assert(run,err)
local env=getgenv and getgenv() or _G
local previous=env.__ALLEN_GENERAL_HUB
local result=run()
local hub=type(result)=="table" and result or nil
if game.GameId==7008097940 then
    local ok,message=pcall(function()
        -- Some protected-loader builds discard return values. Resolve the new
        -- authenticated hub from its published runtime reference as well.
        local deadline=os.clock()+15
        repeat
            local candidate=hub or env.__ALLEN_GENERAL_HUB
            if type(candidate)=="table" and not candidate.Destroyed
                and (candidate~=previous or candidate==result)
                and candidate.Interface and candidate.InterfaceLibrary and candidate.GameTabs then
                hub=candidate;break
            end
            hub=nil
            task.wait(.1)
        until os.clock()>=deadline
        assert(hub,"The licensed hub did not finish opening; re-execute the GitHub hub loader")
        local code=game:HttpGet("https://raw.githubusercontent.com/Allen10111/allen-scripts/main/ui/ink_target_dash.lua?build=dash-ui-2")
        if hub.Destroyed then return end
        local factory,compileError=loadstring(code,"AllenScripts/TargetDashInterface")
        assert(factory,compileError)
        local attach=factory()
        attach(hub)
    end)
    if not ok then warn("[Allen Scripts] Dash + Attack: "..tostring(message)) end
end
return hub or result
