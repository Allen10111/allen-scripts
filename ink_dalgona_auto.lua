local MODE="auto"
-- Completion-only Dalgona controller. No lighter or anti-crack writes.
-- Uses the validated native Dalgona frame; no remote hooks or input injection.
assert(game.GameId==7008097940,"Open Ink Game to use Dalgona")
assert(type(getconnections)=="function" and debug and type(debug.getupvalues)=="function"
    and type(debug.setupvalue)=="function" and type(debug.info)=="function",
    "Dalgona requires connection and upvalue APIs supported by this executor")
local env=getgenv()
local Players=game:GetService("Players")
local LP=Players.LocalPlayer
local RunService=game:GetService("RunService")
local M=env.__ALLEN_DALGONA_MANAGER
if M and not M.Destroyed and not M.CompletionOnly then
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
    M={Controllers={},Context=nil,NextScan=0,Destroyed=false,CompletionOnly=true}
    env.__ALLEN_DALGONA_MANAGER=M
    local legacy={Name="legacy",Cookie=3,Outline=6,Player=9,Character=27,
        Progress=35,Total=36,Allowance=37,Bar=38,Finishing=39,Completed=42,Remote=45}
    local live={Name="captured-live",Cookie=3,Outline=7,Player=10,Character=28,
        Progress=36,Total=37,Allowance=38,Bar=39,Finishing=40,Completed=43,Remote=46}
    local I=live
    local function is(value,class)
        return typeof(value)=="Instance" and value:IsA(class)
    end
    local function visible(bar)
        local playerGui=LP:FindFirstChildOfClass("PlayerGui")
        if not playerGui then return false end
        while bar and bar~=playerGui do
            if is(bar,"GuiObject")and not bar.Visible then return false end
            if is(bar,"ScreenGui")and not bar.Enabled then return false end
            bar=bar.Parent
        end
        return bar==playerGui
    end
    local function finite(value)
        return type(value)=="number"and value==value and math.abs(value)<math.huge
    end
    local function validate(u)
        if type(u)~="table"then return nil,"D03: unreadable frame values"end
        if not is(u[I.Cookie],"Model")or not is(u[I.Outline],"Model")then return nil,"D04: cookie/outline models mismatch"end
        if not u[I.Cookie].Parent or not u[I.Outline].Parent then return nil,"D05: cookie removed"end
        if u[I.Outline].Name~=u[I.Cookie].Name.."Outline"then return nil,"D06: outline name mismatch"end
        if u[I.Player]~=LP or u[I.Character]~=LP.Character then return nil,"D07: player/character mismatch"end
        if not is(u[I.Remote],"RemoteEvent")or not u[I.Remote].Parent then return nil,"D09: native remote mismatch"end
        if (u[I.Finishing]~=nil and type(u[I.Finishing])~="boolean")
            or (u[I.Completed]~=nil and type(u[I.Completed])~="boolean")then return nil,"D13: native finish flags mismatch"end
        if not is(u[I.Bar],"GuiObject")or not visible(u[I.Bar])then return nil,"D10: native progress UI not visible"end
        local progress,total,allowance=u[I.Progress],u[I.Total],u[I.Allowance]
        if not finite(progress)or not finite(total)or not finite(allowance)
            or total<=0 or total%1~=0 or allowance%1~=0 or allowance<0 or allowance>=total
            or progress<0 or (progress>total and not(u[I.Finishing]or u[I.Completed]))then
            return nil,"D11: invalid native progress counts"
        end
        return total-allowance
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
        return context and context.Cookie.Parent and context.Outline.Parent
            and context.Character==LP.Character
    end
    function M:DropContext()
        self.Context=nil
    end
    local function scan()
        M.ScanReason="D01: no DalgonaClient frame callback found"
        for _,connection in ipairs(getconnections(RunService.RenderStepped)) do
            local readable,f=pcall(function()return connection.Function end)
            -- Descriptor Connected metadata is not authoritative in every executor.
            -- Validate live models, owner, visible native UI, and counters instead.
            if readable and type(f)=="function" then
                local ok,source=pcall(debug.info,f,"s")
                if ok and tostring(source):find("DalgonaClient",1,true) then
                    local success,u=pcall(debug.getupvalues,f)
                    if success and type(u)=="table"then
                        I=is(u[7],"Model")and live or legacy
                        local target,reason=validate(u)
                        if target then
                            M.ScanReason=nil
                            return {Function=f,Cookie=u[I.Cookie],Outline=u[I.Outline],
                                Character=u[I.Character],Shape=u[I.Cookie].Name,AutoSubmitted=false}
                        end
                        M.ScanReason=reason
                    else
                        M.ScanReason="D03: cannot read Dalgona frame"
                    end
                end
            end
        end
    end
    function M:Step()
        if not enabled("auto") or not active() then
            if self.Context then self:DropContext() end
            for _,c in pairs(self.Controllers) do if c.Enabled then c.Status="Waiting for Dalgona" end end
            return
        end
        if not valid(self.Context) then
            self:DropContext()
            if os.clock()<self.NextScan then return end
            -- Bound executor introspection while looking for a ready cookie.
            if enabled("auto") then
                local c=self.Controllers.auto
                c.ScanAttempts=(c.ScanAttempts or 0)+1
                if c.ScanAttempts>10 then
                    c:SetEnabled(false)
                    c.Status="Stopped: "..(self.ScanReason or "native controller unavailable")
                    return
                end
            end
            self.NextScan=os.clock()+1;self.Context=scan()
        end
        local context=self.Context
        if not context then
            for _,c in pairs(self.Controllers) do if c.Enabled then c.Status="Waiting: "..(self.ScanReason or "native cookie controller")end end
            return
        end
        local u=debug.getupvalues(context.Function)
        local target,reason=validate(u)
        if not target or u[I.Cookie]~=context.Cookie or u[I.Outline]~=context.Outline then
            error(reason or "D12: native cookie changed before submission",0)
        end
        if enabled("auto") then
            local c=self.Controllers.auto
            local remaining=workspace:GetAttribute("CurrentGameTime")
            if u[I.Finishing] or u[I.Completed] then
                c:SetEnabled(false)
                c.Status=context.AutoSubmitted and "Native completion triggered · awaiting server result" or "Cookie already finished"
            elseif not finite(remaining)or remaining<=0 then
                c:SetEnabled(false)
                c.Status="Dalgona timer ended"
            elseif not context.AutoSubmitted then
                -- The game's next frame performs its own Completed request, visuals and cleanup.
                write(context,I.Progress,math.max(u[I.Progress],target))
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
        local running=enabled("auto")
        if not running then
            if self.Connection then self.Connection:Disconnect();self.Connection=nil end
            elapsed=0
            if self.Context then self:DropContext()end
        elseif not self.Connection then
            elapsed=0;self.Connection=RunService.Heartbeat:Connect(onFrame)
        end
    end
    function M:Create(mode)
        assert(mode=="auto","Only Dalgona autocomplete is supported")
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

