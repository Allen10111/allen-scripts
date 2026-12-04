-- Attach PC-only Dash + Attack controls to the licensed Allen Scripts hub.
return function(hub)
    if game.GameId~=7008097940 or type(hub)~="table" or hub.Destroyed then return end
    local input=game:GetService("UserInputService")
    if not input.KeyboardEnabled or not input.MouseEnabled or input.TouchEnabled
        or game:GetService("GuiService"):IsTenFootInterface() then return end
    if hub.TargetDash and not hub.TargetDash.Destroyed and hub.TargetDashControlsReady then return hub.TargetDash end
    if hub.TargetDash and not hub.TargetDash.Destroyed then hub.TargetDash:Destroy();hub.TargetDash=nil end
    local ui,library=hub.Interface,hub.InterfaceLibrary
    assert(ui and library,"Allen Scripts interface is unavailable")
    local code=game:HttpGet("https://raw.githubusercontent.com/Allen10111/allen-scripts/main/ink_target_dash_assist.lua")
    if hub.Destroyed then return end
    local factory,err=loadstring(code,"AllenScripts/TargetDash")
    assert(factory,err)
    local assist=factory({HubOnly=true})
    if hub.Destroyed then assist:Destroy();return end
    library:OnUnload(function()
        assist:Destroy()
        if hub.TargetDash==assist then hub.TargetDash=nil;hub.TargetDashControlsReady=nil end
    end)
    local ok,message=pcall(function()
    local page=hub.GameTabs and hub.GameTabs.Combat
    if not page then
        page=ui:CreateTab({Name="Dash + Attack",Icon="swords"})
        if hub.GameTabs then hub.GameTabs["Dash + Attack"]=page end
    end
    local section=page:Column("left"):CreateSection({Name="Dash + Attack · PC Only",Icon="swords"})
    section:AddToggle({Name="Enable Dash + Attack",Default=false,NoConfig=true,NoFastMenu=true,
        Description="Dash toward the nearest opponent and send one attack click. Camera stays free.",
        Callback=function(enabled)assist:SetEnabled(enabled)end})
    section:AddButton({Name="Dash + Attack",NoConfig=true,
        Description="Use the button or your chosen keyboard key. Normal range and cooldowns apply.",
        Callback=function()
            if not assist.Enabled then
                ui:Notify({Title="Dash + Attack",Text="Enable Dash + Attack first.",Type="info",Sound=false})
                return
            end
            assist:Dash()
        end})
    local picker
    picker=section:AddKeybind({Name="Dash keybind",Default=assist.Keybind,NoBind=true,
        Flag="InkTargetDashKeybind",Description="Click to change. Escape cancels; Backspace clears.",
        ChangedCallback=function(key)
            local ok,message=assist:SetKeybind(key)
            if not ok then
                if picker then picker:Set(assist.Keybind,true) end
                ui:Notify({Title="Dash keybind",Text=message,Type="warning",Sound=false})
            end
        end})
    end)
    if not ok then assist:Destroy();error(message,0) end
    hub.TargetDash=assist
    hub.TargetDashControlsReady=true
    return assist
end
