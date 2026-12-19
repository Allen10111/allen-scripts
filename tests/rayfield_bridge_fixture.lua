-- Offline compatibility tests. Run with the official Luau CLI from the repo root:
-- luau tests/rayfield_bridge_fixture.lua
local createLibrary=require("../ui/rayfield_allen")
local function signal()
    local s={Connections={}}
    function s:Connect(fn)
        local c={Connected=true,Callback=fn}
        function c:Disconnect()self.Connected=false end
        self.Connections[#self.Connections+1]=c
        return c
    end
    function s:Fire(...)
        for _,c in ipairs(self.Connections)do if c.Connected then c.Callback(...)end end
    end
    return s
end
local workers,cancelled={},{}
local tasks={}
function tasks.spawn(fn)
    local thread=coroutine.create(fn)
    workers[#workers+1]=thread
    assert(coroutine.resume(thread))
    return thread
end
function tasks.wait()coroutine.yield()end
function tasks.cancel(thread)cancelled[thread]=true end
local input={InputBegan=signal()}
function input:GetFocusedTextBox()return nil end
local players={LocalPlayer={WaitForChild=function()return {}end}}
local http={}
function http:JSONEncode(value)return tostring(value.Sample or 0)end
function http:JSONDecode(value)return {Sample=tonumber(value)}end
local fakeGame={GameId=7008097940}
function fakeGame:GetService(name)
    return ({UserInputService=input,Players=players,HttpService=http})[name]
end
function fakeGame:HttpGet()error("Offline fixture must never fetch network code")end
local instances={}
local fakeInstance={}
function fakeInstance.new(class)
    assert(class=="ScreenGui")
    local object={Destroying=signal()}
    function object:Destroy()
        if self.Destroyed then return end
        self.Destroyed=true
        self.Destroying:Fire()
    end
    instances[#instances+1]=object
    return object
end
local function rawControl(kind,props)
    local c={kind=kind,props=props,value=props.value,Sets=0}
    if kind=="ColorPicker"then c.value=props.color end
    if kind=="Dropdown"then c.value=props.value and {props.value}or {}end
    function c:Set(value,silent)
        self.Sets+=1
        self.value=kind=="Dropdown"and {value}or value
        if not silent and props.callback then props.callback(value)end
    end
    function c:SetVisible(value)self.Visible=value end
    function c:Refresh(options)
        self.props.options=options
        if not table.find(options,self.value[1])then self.value={};props.callback(nil)end
    end
    return c
end
local Rayfield={Windows={}}
local environment={}
function Rayfield:CreateWindow(props)
    local w={Props=props,Controls={},Tabs={},UnloadCalls=0,Visible=true}
    function w:CreateTab(options)
        local t={Props=options}
        for _,kind in ipairs({"Toggle","Slider","Dropdown","Input","ColorPicker","Button","Text"})do
            t["Create"..kind]=function(_,p)
                local c=rawControl(kind,p)
                self.Controls[#self.Controls+1]=c
                return c
            end
        end
        function t:CreateSection()end
        self.Tabs[#self.Tabs+1]=t
        return t
    end
    function w:Unload()self.UnloadCalls+=1;self.unloaded=true end
    function w:Notify(props)self.LastNotification=props end
    function w:Navigate(tab)self.Selected=tab end
    function w:Show()self.Visible=true end
    function w:Hide()self.Visible=false end
    function w:ChangeTheme(theme)self.Theme=theme end
    function w:Save()self.Saved=true end
    function w:Load()self.Loaded=true end
    self.Windows[#self.Windows+1]=w
    return w
end
local function build()
    return createLibrary({Rayfield=Rayfield,game=fakeGame,task=tasks,environment=environment,
        Instance=fakeInstance,Enum={KeyCode={RightShift="RightShift"}}})
end
local library=build()
assert(environment.RAYFIELD_ANALYTICS==false)
local ui=library:CreateWindow({Title="Test"})
local native=ui.Raw
assert(native.Props.configuration.customFolder=="AllenScripts")
assert(native.Props.theme.LiveAnimation==false)
local tab=ui:CreateTab({Name="Combat"})
local section=tab:Column("left"):CreateSection({Name="Controls"})
local calls,last=0,nil
local function callback(value)calls+=1;last=value end
local toggle=section:AddToggle({Name="Toggle",Default=false,Callback=callback})
toggle:Set(true,true)
assert(calls==0 and toggle.Raw.value==true)
toggle.Set(false)
assert(calls==1 and last==false)
toggle.Set(false,true)
assert(toggle.Raw.Sets==2,"Unchanged polling must not redraw or save")
toggle.Raw.props.callback(true)
assert(calls==2 and toggle.Value==true)
local slider=section:AddSlider({Name="Speed",Min=1,Max=10,Default=5,Decimals=2,Callback=callback})
assert(slider.Raw.props.increment==.01 and slider.Raw.props.range[1]==1)
slider.Set(7,true)
assert(calls==2 and slider.Raw.value==7)
local dropdown=section:AddDropdown({Name="Phase",Options={"A","B"},Default="A",Callback=callback})
dropdown:Refresh({"B"},true)
assert(calls==2 and dropdown.Value==nil,"Silent refresh must not change gameplay")
dropdown.Set("B",true)
dropdown:Refresh({"C"})
assert(calls==3 and last==nil,"Refresh callback must fire exactly once")
local color={}
local picker=section:AddColorPicker({Name="Color",Default=color})
assert(picker.Raw.props.color==color)
local label=section:AddLabel("Initial")
label:Set("Changed")
assert(native.Controls[#native.Controls].value=="Changed")
local reads=0
section:AddStat({Name="Status",Get=function()reads+=1;return "Ready"end})
assert(#workers==1,"All stats must share one status worker")
assert(coroutine.resume(workers[1]))
assert(reads==1)
local inputConnections=#input.InputBegan.Connections
for _=1,800 do assert(coroutine.resume(workers[1]))end
assert(reads==801 and #workers==1 and #input.InputBegan.Connections==inputConnections,
    "Repeated status ticks must not create more workers or input listeners")
ui:Toggle(false)
assert(not native.Visible)
assert(coroutine.resume(workers[1]))
assert(reads==801,"Hidden-window stats must not be polled")
input.InputBegan:Fire({KeyCode="RightShift"},false)
assert(native.Visible)
ui:SelectTab(tab)
assert(native.Selected==tab.Raw)
ui:Notify({Title="Test",Text="Message"})
assert(native.LastNotification.content=="Message")
local sample=4
library:RegisterFunction("Test.Options",function()return {Sample=sample}end,function(v)sample=v.Sample end)
sample=6
library:SyncFunctions()
assert(library.Functions[1].Control.value=="6")
library.Functions[1].Control.props.callback("8")
assert(sample==8)
local cleaned=0
library:OnUnload(function()cleaned+=1 end)
native:Unload()
library:Unload()
assert(cleaned==1 and native.UnloadCalls==1)
assert(instances[1].Destroyed and cancelled[workers[1]])
for _,c in ipairs(input.InputBegan.Connections)do assert(not c.Connected)end
local second=build()
second:CreateWindow({Title="Second"})
local owner=second.Window.Gui
owner:Destroy()
assert(second.Unloaded and second.RawWindow.unloaded)
for _=1,25 do
    local repeated=build()
    repeated:CreateWindow({Title="Repeated"})
    repeated:Unload()
end
for _,connection in ipairs(input.InputBegan.Connections)do assert(not connection.Connected)end
for _,thread in ipairs(workers)do assert(cancelled[thread])end
print("PASS: Rayfield bridge controls, silent synchronization, config bundles, visibility, one worker, and cleanup")
