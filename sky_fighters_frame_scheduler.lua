-- Owns exactly one frame connection. No connection is installed until Start.
local Scheduler={}
Scheduler.Phases={PreRender=true,PreSimulation=true,PostSimulation=true,Heartbeat=true}
function Scheduler.new(run)
    local self={Run=run,Phase="Heartbeat",Epoch=0}
    function self:Start(phase,callback)
        if not Scheduler.Phases[phase]then return false,"Unknown update phase"end
        if self.Connection and self.Phase==phase and self.Callback==callback then return true end
        local epoch=self.Epoch+1
        local ok,connection=pcall(function()
            return self.Run[phase]:Connect(function(dt)
                if self.Epoch==epoch then callback(dt)end
            end)
        end)
        if not ok then return false,tostring(connection)end
        local old=self.Connection
        self.Epoch,self.Phase,self.Callback,self.Connection=epoch,phase,callback,connection
        if old then old:Disconnect()end
        return true
    end
    function self:SetPhase(phase)
        if not Scheduler.Phases[phase]then return false,"Unknown update phase"end
        if self.Connection then return self:Start(phase,self.Callback)end
        self.Phase=phase
        return true
    end
    function self:Stop()
        self.Epoch+=1
        if self.Connection then self.Connection:Disconnect();self.Connection=nil end
        self.Callback=nil
    end
    return self
end
return Scheduler
