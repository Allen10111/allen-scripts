-- Compatibility layer for the hub's existing control API.
-- Rayfield Gen2 API: https://docs.sirius.menu/rayfield-gen2
-- Dependencies may be injected by offline fixtures; production uses the official stable loader.
return function(deps)
    deps=deps or {}
    local game=deps.game or game
    local task=deps.task or task
    local Instance=deps.Instance or Instance
    local Enum=deps.Enum or Enum
    local UIS=game:GetService("UserInputService")
    local Http=game:GetService("HttpService")
    local Players=game:GetService("Players")
    -- Upstream's explicit opt-out is checked before its analytics client starts.
    local environment=deps.environment or (type(getgenv)=="function"and getgenv()or _G)
    environment.RAYFIELD_ANALYTICS=false
    local Rayfield=deps.Rayfield
    if not Rayfield then
        local source=game:HttpGet("https://sirius.menu/gen2")
        local factory,err=loadstring(source,"AllenScripts/RayfieldGen2")
        assert(factory,err)
        Rayfield=factory()
    end
    local library={Kind="RayfieldGen2",Folder="AllenScriptsUI",Unloaded=false,
        Connections={},UnloadCallbacks={},Stats={},Functions={}}

    function library:OnUnload(callback)
        if self.Unloaded then callback() else self.UnloadCallbacks[#self.UnloadCallbacks+1]=callback end
    end
    function library:Unload()
        if self.Unloaded then return end
        self.Unloaded=true
        for _,connection in ipairs(self.Connections)do connection:Disconnect()end
        table.clear(self.Connections)
        if self.Worker and self.Worker~=coroutine.running()then pcall(task.cancel,self.Worker)end
        self.Worker=nil
        for _,callback in ipairs(self.UnloadCallbacks)do
            local ok,err=pcall(callback)
            if not ok then warn("[Allen Scripts Hub cleanup] "..tostring(err))end
        end
        table.clear(self.UnloadCallbacks)
        if self.RawUnload and not self.RawWindow.unloaded then pcall(self.RawUnload,self.RawWindow)end
        if self.Window and self.Window.Gui then self.Window.Gui:Destroy()end
        table.clear(self.Stats);table.clear(self.Functions)
    end
    function library:SetAccent(color)
        if self.RawWindow and not self.Unloaded then
            self.RawWindow:ChangeTheme({AccentColor=color,AccentStroke=color})
        end
    end
    function library:SyncFunctions()
        if self.SyncingFunctions or self.Unloaded then return end
        self.SyncingFunctions=true
        for _,entry in ipairs(self.Functions)do
            local ok,value=pcall(entry.Get)
            if ok then
                local encoded,json=pcall(Http.JSONEncode,Http,value)
                if encoded and json~=entry.Last then entry.Last=json;entry.Control:Set(json,true)end
            end
        end
        self.SyncingFunctions=false
    end
    function library:RegisterFunction(flag,getter,setter)
        local entry={Get=getter}
        local ok,value=pcall(getter)
        local initial=ok and Http:JSONEncode(value)or "{}"
        -- Custom option bundles use a hidden normal flag, not a polling saver.
        local tab=self.Window:GetProfileTab().Raw
        entry.Control=tab:CreateInput({name=flag,flag=flag,value=initial,
            callback=function(text)
                if self.Unloaded then return end
                local decoded,data=pcall(Http.JSONDecode,Http,text)
                if decoded then setter(data)end
            end})
        entry.Control:SetVisible(false)
        entry.Last=initial
        self.Functions[#self.Functions+1]=entry
    end

    function library:CreateWindow(cfg)
        assert(not self.Window,"Only one window is supported per library instance")
        assert(not self.Unloaded,"Interface is unloaded")
        local raw=Rayfield:CreateWindow({
            name=cfg.Title or "Allen Scripts Hub",subtitle=cfg.Subtitle,
            showName="Allen Scripts",sidebarLayout=true,
            theme={LiveAnimation=false},
            configuration={autoSave=true,autoLoad=true,
                customFolder="AllenScripts",fileName=tostring(game.GameId).."_Gen2"},
        })
        self.RawWindow=raw
        self.RawUnload=raw.Unload
        local ui={Raw=raw,Open=true,Tabs={},Watermark={Visible=false},
            ToggleKey=cfg.ToggleKey or Enum.KeyCode.RightShift}
        self.Window=ui
        -- Ownership sentinel lets existing backend Destroy paths unload the real window.
        local owner=Instance.new("ScreenGui")
        owner.Name="AllenScriptsRayfieldOwner"
        owner.ResetOnSpawn=false
        owner.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
        ui.Gui=owner
        self.Connections[#self.Connections+1]=owner.Destroying:Connect(function()self:Unload()end)
        raw.Unload=function()self:Unload()end
        local show,hide,toggle=raw.Show,raw.Hide,raw.ToggleHide
        raw.Show=function(...)ui.Open=true;return show(...)end
        raw.Hide=function(...)ui.Open=false;return hide(...)end
        if toggle then raw.ToggleHide=function(...)ui.Open=not ui.Open;return toggle(...)end end

        function ui:Notify(message)
            if library.Unloaded then return end
            raw:Notify({title=message.Title or "Allen Scripts Hub",
                content=tostring(message.Text or ""),duration=message.Duration or 5})
        end
        local function invoke(callback,value)
            if library.Unloaded then return end
            if callback then
                local ok,err=pcall(callback,value)
                if not ok then ui:Notify({Title="Control error",Text=tostring(err)});return end
            end
            library:SyncFunctions()
        end
        local function valueControl(target,kind,config)
            local control={Value=config.Default}
            local props={name=config.Name,description=config.Description or config.Tooltip,
                flag=config.Flag,forgetState=config.NoConfig==true,value=config.Default}
            props.callback=function(value)
                control.Value=value
                if not control.Muted then invoke(config.Callback,value)end
            end
            if kind=="Slider"then
                props.range={config.Min or 0,config.Max or 100}
                props.increment=config.Step or 10^-(config.Decimals or 0)
                props.suffix=config.Suffix
            elseif kind=="Dropdown"then
                props.options=config.Options or {};props.multiSelect=false
            elseif kind=="ColorPicker"then
                props.color=config.Default
            end
            local native=target["Create"..kind](target,props)
            assert(native,"Rayfield could not create "..tostring(config.Name))
            control.Raw=native
            -- Hub helpers use both Set(value, silent) and :Set(value, silent).
            function control.Set(a,b,c)
                local value,silent=a,b
                if a==control then value,silent=b,c end
                if library.Unloaded or control.Value==value then return end
                control.Value=value
                native:Set(value,true)
                if not silent then invoke(config.Callback,value)end
            end
            function control.Refresh(a,b,c)
                local options,silent=a,b
                if a==control then options,silent=b,c end
                local previous=control.Value
                control.Muted=true
                local ok,err=pcall(native.Refresh,native,options)
                control.Muted=false
                if not ok then error(err,0)end
                local selected=native.value
                if kind=="Dropdown"and type(selected)=="table"then selected=selected[1]end
                control.Value=selected
                if not silent and previous~=selected then invoke(config.Callback,selected)end
            end
            return control
        end
        local function section(target)
            local result={}
            function result:AddToggle(config)return valueControl(target,"Toggle",config)end
            function result:AddSlider(config)return valueControl(target,"Slider",config)end
            function result:AddDropdown(config)return valueControl(target,"Dropdown",config)end
            function result:AddTextbox(config)return valueControl(target,"Input",config)end
            function result:AddColorPicker(config)return valueControl(target,"ColorPicker",config)end
            function result:AddButton(config)
                return target:CreateButton({name=config.Name,
                    description=config.Description or config.Tooltip,
                    callback=function()invoke(config.Callback)end})
            end
            function result:AddLabel(text)
                local native=target:CreateText({text=tostring(text)})
                local label={}
                function label.Set(a,b)
                    if not library.Unloaded then native:Set(tostring(a==label and b or a))end
                end
                return label
            end
            function result:AddStat(config)
                local native=target:CreateText({name=config.Name,text="Waiting"})
                library.Stats[#library.Stats+1]={Control=native,Get=config.Get}
                return native
            end
            return result
        end
        function ui:CreateTab(config)
            local tab={Raw=raw:CreateTab({name=config.Name}),
                LeftCol={Frame={}},RightCol={Frame={}}}
            self.Tabs[#self.Tabs+1]=tab
            -- Existing layout hints are metadata; Gen2 owns the actual layout.
            function tab:Column()
                return {CreateSection=function(_,options)
                    self.Raw:CreateSection({name=options.Name,forgetState=true})
                    return section(self.Raw)
                end}
            end
            return tab
        end
        function ui:SelectTab(tab)
            if not library.Unloaded and tab then raw:Navigate(tab.Raw or tab)end
        end
        function ui:GetProfileTab()
            if not self.Profile then self.Profile=self:CreateTab({Name="About"})end
            return self.Profile
        end
        function ui:AddSettingsTab()
            if self.Settings then return self.Settings end
            self.Settings=self:CreateTab({Name="Hub Settings"})
            local settings=self.Settings:Column():CreateSection({Name="Interface"})
            settings:AddLabel("Rayfield Gen2 · Right Shift toggles the hub. Use Rayfield Settings for themes and configurations.")
            settings:AddButton({Name="Save settings",Callback=function()library:SyncFunctions();raw:Save()end})
            settings:AddButton({Name="Load settings",Callback=function()raw:Load()end})
            settings:AddButton({Name="Unload hub",Callback=function()library:Unload()end})
            return self.Settings
        end
        function ui:Toggle(value)
            if library.Unloaded then return end
            if value==nil then value=not self.Open end
            self.Open=value==true
            if self.Open then raw:Show()else raw:Hide()end
        end
        function ui:SetToggleKey(key)self.ToggleKey=key end
        self.Connections[#self.Connections+1]=UIS.InputBegan:Connect(function(input,processed)
            if not processed and not UIS:GetFocusedTextBox()and input.KeyCode==ui.ToggleKey
                and (not raw.settings or raw.settings.toggleKeybind~=ui.ToggleKey)then ui:Toggle()end
        end)
        -- One bounded status worker for every stat; no per-stat frame connections.
        self.Worker=task.spawn(function()
            while not library.Unloaded do
                task.wait(.75)
                if library.Unloaded then break end
                if raw.unloaded then library:Unload();break end
                if ui.Open then
                    for _,entry in ipairs(library.Stats)do
                        local ok,value=pcall(entry.Get)
                        local text=ok and tostring(value)or "Unavailable"
                        if entry.Last~=text then entry.Last=text;entry.Control:Set(text)end
                    end
                end
            end
        end)
        return ui
    end
    return library
end
