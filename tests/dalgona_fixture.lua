-- Synthetic executor/Roblox fixture, not a live game or server test.
return function(sources)
    local passed=0
    local function check(value,message)assert(value,message);passed+=1 end
    local function create(options)
        options=options or {}
        local now=0
        local writes={}
        local globals={}
        local frames={}
        local function object(class,name)
            local obj={ClassName=class,Name=name,Parent={}}
            function obj:IsA(expected)return self.ClassName==expected end
            return obj
        end
        local character=object("Model","Character")
        local humanoid={Health=100}
        function character:FindFirstChildOfClass(class)if class=="Humanoid"then return humanoid end end
        function character:FindFirstChild()return nil end
        local player={Character=character,Attributes={}}
        function player:GetAttribute(key)return self.Attributes[key]end
        function player:SetAttribute(key,value)self.Attributes[key]=value end
        local run={RenderStepped={},Heartbeat={Connections={}}}
        function run.Heartbeat:Connect(callback)
            local c={Connected=true,Callback=callback}
            function c:Disconnect()self.Connected=false end
            self.Connections[#self.Connections+1]=c
            return c
        end
        local workspace={}
        function workspace:FindFirstChild(name)
            if name=="Values"then return {FindFirstChild=function()return {Value="Dalgona"}end}end
        end
        function workspace:GetAttribute()return options.Timer==nil and 300 or options.Timer end
        local frame=function()end
        local close=function()end
        local crack=function()end
        local fear={ClassName="NumberValue",Value=25}
        function fear:IsA(class)return class=="NumberValue"end
        local cookie=object("Model","Circle")
        local outline=object("Model","CircleOutline")
        local remote=object("RemoteEvent","NativeRemote")
        function remote:FireServer()error("Adapter must never send raw completion requests")end
        local u={
            [3]=cookie,[6]=outline,[9]=player,[11]=false,[24]=0,[27]=character,
            [35]=0,[36]=100,[37]=5,[40]=0,[41]=crack,[45]=remote,[65]=close,
            [78]={GetRadii=function()end,Distance=function()end,LighterRadius=function()end},
            [79]=17.5,
        }
        if options.InvalidLayout then u[78]={}end
        local crackValues={[4]=0,[5]=fear,[10]=remote,[15]=cookie,[18]=outline}
        if options.RuntimeLayout then
            local shifted={}
            for index,value in pairs(u)do shifted[index>=6 and index+1 or index]=value end
            u=shifted
            u[6]={}
            u[35],u[36],u[37],u[38]=20,20,30,2
            u[78]=object("Model","CircleOutline")
            u[80],u[81],u[82],u[83]=nil,.02,.02,.035
        end
        frames[frame],frames[crack],frames[close]=u,crackValues,{}
        local descriptor={Function=frame,Connected=true}
        local fakeDebug={}
        function fakeDebug.info()return "ReplicatedStorage.Modules.Games.DalgonaClient"end
        function fakeDebug.getupvalues(fn)return assert(frames[fn],"Unexpected native closure")end
        function fakeDebug.setupvalue(fn,index,value)
            writes[#writes+1]={Index=index,Value=value}
            frames[fn][index]=value
            if fn==frame and index==83 then crackValues[1]=value end
        end
        local fakeGame={GameId=7008097940}
        function fakeGame:GetService(name)
            return ({Players={LocalPlayer=player},RunService=run})[name]
        end
        local environment=setmetatable({
            game=fakeGame,workspace=workspace,debug=fakeDebug,
            os={clock=function()return now end},getgenv=function()return globals end,
            getconnections=function(signal)assert(signal==run.RenderStepped);return {descriptor}end,
            typeof=function(value)return type(value)=="table"and value.ClassName and "Instance"or type(value)end,
            warn=function()end,
        },{__index=getfenv()})
        local fixture={U=u,Writes=writes,Globals=globals,Fear=fear,Player=player}
        function fixture:Load(mode)
            local fn=assert(loadstring(sources[mode],"DalgonaFixture/"..mode))
            setfenv(fn,environment)
            return fn()
        end
        function fixture:Tick()
            now+=1
            for _,connection in ipairs(run.Heartbeat.Connections)do
                if connection.Connected then connection.Callback(1)end
            end
        end
        function fixture:Active()
            local count=0
            for _,connection in ipairs(run.Heartbeat.Connections)do if connection.Connected then count+=1 end end
            return count
        end
        return fixture
    end
    local f=create()
    local auto=f:Load("auto")
    check(f:Active()==0,"OFF must not install an engine")
    auto:SetEnabled(true)
    check(f.U[35]==95 and auto.Requests==1,"Ready cookie must submit during the tap without waiting for a heartbeat")
    f:Tick()
    check(f.U[35]==95,"Completion must use total minus native allowance")
    check(auto.Requests==1 and not auto.Enabled and f:Active()==0,"Completion must be one-shot and stop")
    check(f.U[79]==17.5,"Completion must not alter lighter growth")
    local count=#f.Writes
    f:Tick()
    check(#f.Writes==count,"No writes after completion stops")
    f=create()
    local anti=f:Load("anticrack")
    anti:SetEnabled(true)
    check(f.U[83]==true and f.U[79]==17.5,"Anti-crack must own guard 83, never growth slot 79")
    check(f.Fear.Value==0,"Native fear value should be reset")
    anti:SetEnabled(false)
    check(f.U[83]==nil and f:Active()==0,"Guard ownership must restore on OFF")
    f=create({Timer=0})
    auto=f:Load("auto");auto:SetEnabled(true);f:Tick()
    check(#f.Writes==0 and not auto.Enabled,"Expired round must not complete")
    f=create({InvalidLayout=true})
    auto=f:Load("auto");auto:SetEnabled(true)
    for _=1,11 do f:Tick()end
    check(not auto.Enabled and #f.Writes==0 and f:Active()==0,"Unknown layout must stop scanning without writes")
    f=create()
    anti=f:Load("anticrack");anti:SetEnabled(true)
    f.U[36]=math.huge;f:Tick()
    check(not anti.Enabled and f.U[35]==0 and f:Active()==0,"Changed/nonfinite layout must fail closed")
    for _,first in ipairs({"auto","lighter","anticrack"})do
        f=create()
        local original=f:Load(first)
        local manager=f.Globals.__ALLEN_DALGONA_MANAGER
        for _,mode in ipairs({"auto","lighter","anticrack"})do
            if mode~=first then f:Load(mode)end
        end
        check(manager==f.Globals.__ALLEN_DALGONA_MANAGER and not original.Destroyed,
            "Load order must not replace the corrected manager")
    end
    f=create()
    anti=f:Load("anticrack");anti:SetEnabled(true)
    local manager=f.Globals.__ALLEN_DALGONA_MANAGER
    auto=f:Load("auto")
    check(manager==f.Globals.__ALLEN_DALGONA_MANAGER and anti.Enabled,
        "Loading completion must not disable active anti-crack")
    auto:SetEnabled(true);f:Tick()
    check(not auto.Enabled and anti.Enabled and f:Active()==1,"Completion must preserve separately enabled controls")
    -- Native completion moves remaining outline parts and increments progress again.
    f.U[35],f.U[39],f.U[42]=195,true,true
    f:Tick()
    check(anti.Enabled,"Finished native overshoot must not be mistaken for a changed layout")
    anti:SetEnabled(false)
    check(f:Active()==0 and f.U[83]==nil,"Last control OFF must release everything")
    f=create({RuntimeLayout=true})
    auto=f:Load("auto");auto:SetEnabled(true)
    check(f.U[36]==28 and f.U[35]==20,"Captured live layout must update current progress, not last-displayed progress")
    check(auto.Requests==1 and not auto.Enabled and f:Active()==0,"Live-layout submission must be immediate and one-shot")
    check(#f.Writes==1 and f.Writes[1].Index==36,"Captured layout must write only the validated progress slot")
    check(f.U[83]==.035 and f.U[80]==nil,"Live radius and lighter-growth slots must remain untouched")
    for _,mode in ipairs({"anticrack","lighter"})do
        f=create({RuntimeLayout=true})
        local state=f:Load(mode);state:SetEnabled(true)
        check(not state.Enabled and #f.Writes==0 and f:Active()==0,
            "Unverified live auxiliary handlers must fail closed without writes")
        check(state.Status:find("Tap only",1,true)~=nil,"Unsupported live handlers must explain their restriction")
    end
    print("PASS: "..passed.." Dalgona synthetic checks; no live Roblox or server calls")
end
