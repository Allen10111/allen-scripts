local MODE="anticrack"
-- Headless Dalgona controls. MODE is supplied by the hub build.
-- Uses the validated native Dalgona frame; no remote hooks or input injection.
assert(game.GameId==7008097940,"Open Ink Game to use Dalgona")
assert(type(getconnections)=="function" and debug and type(debug.getupvalues)=="function"
    and type(debug.setupvalue)=="function" and type(debug.info)=="function",
    "Dalgona requires connection and upvalue APIs supported by this executor")
local env=getgenv()
local Players=game:GetService("Players")
local LP=Players.LocalPlayer
local RunService=game:GetService("RunService")
local function connectionAlive(connection)
    if not connection then return false end
    local ok,value=pcall(function()return connection.Connected end)
    -- Executor descriptors may omit Connected; the native cookie is validated below.
    return not ok or value~=false
end
local M=env.__ALLEN_DALGONA_MANAGER
if M and not M.Destroyed and (M.NativeLayout~=3 or not M.ImmediateCompletion) then
    M.Destroyed=true
    pcall(M.DropContext,M)
    if M.Connection then pcall(function()M.Connection:Disconnect()end)end
    for mode,c in pairs(M.Controllers or {})do
        c.Enabled=false;c.Destroyed=true
        local key="__ALLEN_DALGONA_"..mode
        if env[key]==c then env[key]=nil end
    end
    env.__ALLEN_DALGONA_MANAGER=nil;M=nil
end
if not M or M.Destroyed then
    M={Controllers={},Context=nil,NextScan=0,Destroyed=false,ConnectionCompat=true,StopsWhenOff=true,OneShotAuto=true,NativeLayout=3,ImmediateCompletion=true}
    env.__ALLEN_DALGONA_MANAGER=M
    local I={Cookie=3,Outline=6,Player=9,LighterReady=11,LighterModel=12,LighterViewport=13,
        LighterCamera=14,OpenTrack=20,CloseTrack=22,Flame=23,LighterGeneration=24,
        LighterOpen=25,Character=27,Progress=35,Total=36,Allowance=37,Finishing=39,
        Cracks=40,CrackFunction=41,Completed=42,Remote=45,CloseLighter=65,Rework=78,Guard=83}
    local legacyLayout=I
    -- Observed live layout, not the ordering in decompiler upvalue comments.
    -- The trailing crack guard was absent from the report; do not guess it.
    local runtimeLayout={Cookie=3,Outline=7,Player=10,LighterReady=12,LighterModel=13,
        LighterViewport=14,LighterCamera=15,OpenTrack=21,CloseTrack=23,Flame=24,
        LighterGeneration=25,LighterOpen=26,Character=28,Progress=36,Total=37,
        Allowance=38,Finishing=40,Cracks=41,CrackFunction=42,Completed=43,Remote=46,
        CloseLighter=66,Rework=79,Guard=false,AutoOnly=true}
    local function finite(value)
        return type(value)=="number"and value==value and math.abs(value)<math.huge
    end
    local function targetProgress(u)
        local total,allowance,progress=u[I.Total],u[I.Allowance],u[I.Progress]
        if not finite(total)or not finite(allowance)or not finite(progress)then return end
        if total<=0 or total%1~=0 or allowance~=math.ceil(total*.05)or progress<0 then return end
        if progress>total and not(u[I.Finishing]or u[I.Completed])then return end
        local target=total-allowance
        if target>0 then return target end
    end
    local function is(value,class)
        return typeof(value)=="Instance" and value:IsA(class)
    end
    local function enabled(mode)
        local c=M.Controllers[mode];return c and c.Enabled and not c.Destroyed
    end
    local function active()
        local c=LP.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        local values=workspace:FindFirstChild("Values")
        local current=values and values:FindFirstChild("CurrentGame")
        return current and current.Value=="Dalgona" and h and h.Health>0 and not c:FindFirstChild("Dead")
    end
    local function write(context,index,value)
        debug.setupvalue(context.Function,index,value)
    end
    local function valid(context)
        return context and connectionAlive(context.Connection) and context.Cookie.Parent and context.Outline.Parent
            and context.Character==LP.Character
    end
    local function releaseGuard(context)
        if context and context.GuardOwned then
            local ok,u=pcall(debug.getupvalues,context.Function)
            if ok and u[I.Guard]==true then pcall(write,context,I.Guard,context.OriginalGuard) end
            context.GuardOwned=false
        end
    end
    local function releaseLighter(context)
        if M.LighterSet then
            if LP:GetAttribute("HasLighter")==true then LP:SetAttribute("HasLighter",M.OriginalLighter) end
            M.LighterSet=false;M.OriginalLighter=nil
        end
        if not context or not context.LighterOwned then return end
        context.LighterOwned=false
        -- Invalidate native animation timers before clearing our temporary lighter.
        local u=debug.getupvalues(context.Function)
        write(context,I.LighterGeneration,(u[I.LighterGeneration] or 0)+2)
        write(context,I.LighterOpen,nil)
        local close=u[I.CloseLighter]
        if type(close)=="function" then
            local values=debug.getupvalues(close)
            local sound=values[8] -- u68, validated against the supplied close-lighter closure.
            if is(sound,"Sound") then sound:Stop();sound:Destroy();debug.setupvalue(close,8,nil) end
        end
        for _,index in ipairs({I.OpenTrack,I.CloseTrack}) do
            local track=u[index]
            if is(track,"AnimationTrack") then track:Stop(0);track:Destroy() end
            write(context,index,nil)
        end
        for _,index in ipairs({I.LighterModel,I.LighterViewport,I.LighterCamera,I.Flame}) do
            local object=u[index]
            if typeof(object)=="Instance" then object:Destroy() end
            write(context,index,nil)
        end
        write(context,I.LighterReady,nil)
    end
    function M:DropContext()
        local context=self.Context
        pcall(releaseGuard,context);pcall(releaseLighter,context)
        self.Context=nil
    end
    local function scan()
        for _,connection in ipairs(getconnections(RunService.RenderStepped)) do
            local readable,f=pcall(function()return connection.Function end)
            if readable and type(f)=="function" and connectionAlive(connection) then
                local ok,source=pcall(debug.info,f,"s")
                if ok and tostring(source):find("DalgonaClient",1,true) then
                    local success,u=pcall(debug.getupvalues,f)
                    if success and type(u)=="table"then
                        I=u[10]==LP and u[28]==LP.Character and is(u[7],"Model")and runtimeLayout or legacyLayout
                    end
                    if success and is(u[I.Cookie],"Model") and is(u[I.Outline],"Model")
                        and u[I.Outline].Name==u[I.Cookie].Name.."Outline" and u[I.Player]==LP
                        and u[I.Character]==LP.Character and is(u[I.Remote],"RemoteEvent")
                        and targetProgress(u)~=nil and type(u[I.CrackFunction])=="function"
                        and type(u[I.Rework])=="table"and type(u[I.Rework].GetRadii)=="function"
                        and type(u[I.Rework].Distance)=="function"and type(u[I.Rework].LighterRadius)=="function"
                        and (u[I.Guard]==nil or type(u[I.Guard])=="boolean")
                        and type(u[I.CloseLighter])=="function" and type(u[I.LighterGeneration])=="number" then
                        local crack=I.AutoOnly and {}or debug.getupvalues(u[I.CrackFunction])
                        -- A second closure validates the same outline, cookie, crack counter and remote.
                        if I.AutoOnly or (crack[15]==u[I.Cookie] and crack[18]==u[I.Outline] and crack[10]==u[I.Remote]
                            and crack[4]==u[I.Cracks] and crack[1]==u[I.Guard])then
                            return {Function=f,Connection=connection,Cookie=u[I.Cookie],Outline=u[I.Outline],
                                Character=u[I.Character],Shape=u[I.Cookie].Name,BoundAt=os.clock(),
                                Fear=is(crack[5],"NumberValue") and crack[5] or nil,AutoSubmitted=false}
                        end
                    end
                end
            end
        end
    end
    function M:Step()
        if not (enabled("auto") or enabled("lighter") or enabled("anticrack")) or not active() then
            if self.Context or self.LighterSet then self:DropContext() end
            for _,c in pairs(self.Controllers) do if c.Enabled then c.Status="Waiting for Dalgona" end end
            return
        end
        if not valid(self.Context) then
            self:DropContext()
            if os.clock()<self.NextScan then return end
            -- Bound executor introspection when only Auto-complete is running.
            if enabled("auto") and not enabled("lighter") and not enabled("anticrack") then
                local c=self.Controllers.auto
                c.ScanAttempts=(c.ScanAttempts or 0)+1
                if c.ScanAttempts>10 then
                    c:SetEnabled(false)
                    c.Status="Stopped: native controller unavailable; retry during Dalgona"
                    return
                end
            end
            self.NextScan=os.clock()+1;self.Context=scan()
        end
        local context=self.Context
        if not context then
            for _,c in pairs(self.Controllers) do if c.Enabled then c.Status="Waiting for native cookie controller" end end
            return
        end
        if I.AutoOnly then
            for _,mode in ipairs({"lighter","anticrack"})do
                local c=self.Controllers[mode]
                if c and c.Enabled then
                    c:SetEnabled(false)
                    c.Status="Stopped: this live layout is verified for Tap only"
                end
            end
            if not enabled("auto")then return end
        end
        local u=debug.getupvalues(context.Function)
        if u[I.Cookie]~=context.Cookie or u[I.Outline]~=context.Outline
            or u[I.Character]~=context.Character or not targetProgress(u)then
            error("Native Dalgona layout changed; stopped without writing")
        end
        if enabled("anticrack") then
            if not context.GuardOwned then context.OriginalGuard=u[I.Guard];context.GuardOwned=true end
            write(context,I.Guard,true)
            if context.Fear and context.Fear.Value~=0 then context.Fear.Value=0 end
            self.Controllers.anticrack.Status="Wrong-click protection · "..context.Shape
        else releaseGuard(context) end
        if enabled("lighter") then
            if not self.LighterSet then
                self.OriginalLighter=LP:GetAttribute("HasLighter");self.LighterSet=true
                context.LighterOwned=not u[I.LighterReady] and self.OriginalLighter~=true
                LP:SetAttribute("HasLighter",true)
            end
            self.Controllers.lighter.Status=u[I.LighterReady] and "Native lighter ready · hold to use" or "Enabling native lighter"
        elseif self.LighterSet then releaseLighter(context) end
        if enabled("auto") then
            local c=self.Controllers.auto
            local remaining=workspace:GetAttribute("CurrentGameTime")
            if u[I.Finishing] or u[I.Completed] then
                c:SetEnabled(false)
                c.Status=context.AutoSubmitted and "Native completion triggered · awaiting server result" or "Cookie already finished"
            elseif not finite(remaining)or remaining<=0 then
                c:SetEnabled(false)
                c.Status="Dalgona timer unavailable or ended"
            elseif not context.AutoSubmitted then
                -- The game's next frame performs its own Completed request, visuals and cleanup.
                write(context,I.Progress,math.max(u[I.Progress],targetProgress(u)))
                context.AutoSubmitted=true;c.Requests+=1
                -- Stop inspecting this closure before native UI teardown.
                c:SetEnabled(false)
                c.Status="Completion requested · "..context.Shape.." · auto stopped"
            end
        end
    end
    local elapsed=0
    local function onFrame(dt)
        if M.Destroyed then return end
        elapsed+=dt;if elapsed<.05 then return end;elapsed=0
        local ok,err=pcall(M.Step,M)
        if not ok then
            for _,c in pairs(M.Controllers)do c.Enabled=false;c.Status="Stopped: "..tostring(err):sub(1,120)end
            M:DropContext();M:SyncEngine();warn("[Allen Dalgona] "..tostring(err))
        end
    end
    function M:SyncEngine()
        local running=enabled("auto")or enabled("lighter")or enabled("anticrack")
        if not running then
            if self.Connection then self.Connection:Disconnect();self.Connection=nil end
            elapsed=0
            if self.Context or self.LighterSet then self:DropContext()end
        elseif not self.Connection then
            elapsed=0;self.Connection=RunService.Heartbeat:Connect(onFrame)
        end
    end
    function M:Create(mode)
        local key="__ALLEN_DALGONA_"..mode
        if self.Controllers[mode] then
            self.Controllers[mode]:SetEnabled(false)
            self.Controllers[mode].Destroyed=true
        end
        local c={HubOnly=true,Enabled=false,Destroyed=false,Status="Off",Requests=0}
        function c:SetEnabled(value)
            if self.Destroyed then return end
            value=value==true
            if self.Enabled==value then return end
            self.Enabled=value
            if not self.Enabled then
                if mode=="anticrack" then releaseGuard(M.Context) end
                if mode=="lighter" then releaseLighter(M.Context) end
                self.Status="Off"
            else self.Status="Waiting for Dalgona";self.ScanAttempts=0;M.NextScan=0 end
            M:SyncEngine()
            if self.Enabled then
                local ok,err=pcall(M.Step,M)
                if not ok then
                    self.Enabled=false;self.Status="Stopped: "..tostring(err):sub(1,120)
                    M:DropContext();M:SyncEngine();error(err,0)
                end
            end
        end
        function c:GetSnapshot() return {Enabled=self.Enabled,Status=self.Status,Requests=self.Requests} end
        function c:Destroy()
            if self.Destroyed then return end
            self:SetEnabled(false);self.Destroyed=true
            if M.Controllers[mode]==self then M.Controllers[mode]=nil end
            if env[key]==self then env[key]=nil end
            if not next(M.Controllers) then
                M:DropContext();M.Destroyed=true;if M.Connection then M.Connection:Disconnect();M.Connection=nil end
                if env.__ALLEN_DALGONA_MANAGER==M then env.__ALLEN_DALGONA_MANAGER=nil end
            end
        end
        self.Controllers[mode]=c;env[key]=c
        return c
    end
end
return M:Create(MODE)

