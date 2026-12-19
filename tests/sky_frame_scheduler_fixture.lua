local Scheduler=require("../sky_fighters_frame_scheduler")
local attach=require("../ui/sky_fighters_dodge_controls")
local run={}
local connections={}
for phase in pairs(Scheduler.Phases)do
    run[phase]={}
    local event=run[phase]
    function event:Connect(callback)
        if self.Fail then error("Simulated unavailable frame event")end
        local connection={Connected=true,Callback=callback,Phase=phase}
        function connection:Disconnect()self.Connected=false end
        connections[#connections+1]=connection
        return connection
    end
end
local function count()
    local total=0
    for _,connection in ipairs(connections)do if connection.Connected then total+=1 end end
    return total
end
local scheduler=Scheduler.new(run)
local ticks,totalDt=0,0
local function tick(dt)ticks+=1;totalDt+=dt end
assert(count()==0)
for _,phase in ipairs({"PreRender","PreSimulation","PostSimulation","Heartbeat"})do
    assert(scheduler:SetPhase(phase))
    assert(count()==0,"Changing an OFF setting must not start an engine")
end
assert(scheduler:Start("Heartbeat",tick))
assert(count()==1)
local previous
for _,phase in ipairs({"PreRender","PreSimulation","PostSimulation","Heartbeat"})do
    previous=scheduler.Connection
    assert(scheduler:SetPhase(phase))
    assert(count()==1 and scheduler.Phase==phase)
    local before=ticks
    if previous~=scheduler.Connection then previous.Callback(.25);assert(ticks==before)end
    scheduler.Connection.Callback(.016)
    assert(ticks==before+1)
end
assert(totalDt==.064)
local retained=scheduler.Connection
assert(scheduler:SetPhase("Heartbeat"))
assert(retained==scheduler.Connection,"Same phase must not reconnect")
run.PreRender.Fail=true
assert(not scheduler:SetPhase("PreRender"))
assert(scheduler.Connection==retained and retained.Connected and count()==1)
assert(not scheduler:SetPhase("Unknown"))
assert(scheduler.Phase=="Heartbeat")
scheduler:Stop()
local before=ticks
retained.Callback(.25)
assert(ticks==before and count()==0)
scheduler:Stop()
run.PreRender.Fail=false
for _=1,30 do
    assert(scheduler:Start("PreRender",tick))
    scheduler:Stop()
end
assert(count()==0,"Repeated enable/disable cycles must release all frame listeners")

local section={}
local function control(cfg)
    local c={Config=cfg,Value=cfg.Default}
    function c.Set(value,silent)
        assert(silent,"Synchronization must be silent")
        c.Value=value
    end
    return c
end
function section:AddSlider(cfg)return control(cfg)end
function section:AddDropdown(cfg)return control(cfg)end
function section:AddLabel(text)self.Description=text end
local env={}
local controls=attach(section,env)
assert(controls.DodgeUpdatePhase.Value=="Heartbeat")
assert(controls.DodgeUpdatePhase.Config.Flag=="Allen.Sky.DodgeUpdatePhase")
assert(#controls.DodgeUpdatePhase.Config.Options==4)
assert(controls.DodgeUpdatePhase.Config.Callback("PreSimulation"))
assert(env.__ALLEN_SKY_COMBAT_CONFIG.DodgeUpdatePhase=="PreSimulation"and count()==0)
assert(not controls.DodgeUpdatePhase.Config.Callback("Unknown"))
local applied={}
local full={Enabled=true,Phase="PreSimulation"}
function full:SetOption(name,value)
    applied[#applied+1]={Name=name,Value=value}
    self[name]=value
    return true
end
env.__ALLEN_MATCH_combat=full
env.__ALLEN_MATCH_dodgeitem=full
assert(controls.DodgeUpdatePhase.Config.Callback("PostSimulation"))
assert(#applied==1 and applied[1].Name=="DodgeUpdatePhase","Managed controller must update once")
env.__ALLEN_MATCH_dodge={SetOption=function()return false,"Simulated rejection"end}
assert(not controls.DodgeUpdatePhase.Config.Callback("PreRender"))
assert(env.__ALLEN_SKY_COMBAT_CONFIG.DodgeUpdatePhase=="PostSimulation")
assert(full.DodgeUpdatePhase=="PostSimulation","Failed multi-controller update must roll back")
env.__ALLEN_MATCH_dodge=nil
assert(controls.DodgeReactionMs.Config.Callback(20))
assert(env.__ALLEN_SKY_COMBAT_CONFIG.DodgeReactionMs==20)
print("PASS: four phases, live swapping, failure retention, stale callback guards, OFF cleanup, UI persistence flag, and managed-controller updates")
