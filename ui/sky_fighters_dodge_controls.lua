-- Sky Fighters Dodge options. Creating controls never enables gameplay.
return function(section, env)
    local controls = {}
    local phases={"PreRender","PreSimulation","PostSimulation","Heartbeat"}
    local allowed={}
    for _,phase in ipairs(phases)do allowed[phase]=true end
    local function milliseconds(value, fallback)
        local n = tonumber(value)
        if not n or n ~= n or math.abs(n) == math.huge then return fallback end
        return math.clamp(math.floor(n + .5), 1, 100)
    end
    local function config()
        local c = env.__ALLEN_SKY_COMBAT_CONFIG
        if type(c) ~= "table" then c = {}; env.__ALLEN_SKY_COMBAT_CONFIG = c end
        c.DodgeReactionMs = milliseconds(c.DodgeReactionMs, 5)
        if not allowed[c.DodgeUpdatePhase]then c.DodgeUpdatePhase="Heartbeat"end
        return c
    end
    local function sync()
        local c=config()
        if controls.DodgeReactionMs then controls.DodgeReactionMs.Set(c.DodgeReactionMs, true)end
        if controls.DodgeUpdatePhase then controls.DodgeUpdatePhase.Set(c.DodgeUpdatePhase,true)end
    end
    local function setOption(name,value)
        local c = config()
        local previous = c[name]
        if name=="DodgeReactionMs"then value=milliseconds(value,previous)
        elseif name~="DodgeUpdatePhase"or not allowed[value]then return false,"Unknown update phase"end
        local targets, seen = {}, {}
        local function include(state)
            if type(state) == "table" and not state.Destroyed and not seen[state]
                and type(state.SetOption) == "function" then
                seen[state] = true
                targets[#targets + 1] = state
            end
        end
        local full = env.__ALLEN_MATCH_combat
        if type(full) == "table" and full.Enabled then include(full) end
        include(env.__ALLEN_MATCH_dodgeitem)
        include(env.__ALLEN_MATCH_dodge)
        local applied={}
        for _, state in ipairs(targets) do
            local called, accepted, err = pcall(state.SetOption, state, name, value)
            if not called or accepted == false then
                -- Match controllers share this table; retain the previous setting
                -- if any current controller rejects the option.
                for i=#applied,1,-1 do pcall(applied[i].SetOption,applied[i],name,previous)end
                c[name] = previous
                sync()
                return false, called and err or accepted
            end
            applied[#applied+1]=state
        end
        c[name] = value
        sync()
        return true
    end
    controls.DodgeReactionMs = section:AddSlider({
        Name = "Dodge Reaction Interval", Min = 1, Max = 100,
        Default = config().DodgeReactionMs, Decimals = 0, Suffix = " ms", Flag = "Allen.Sky." .. "DodgeReactionMs",
        Tooltip = "Time between local threat checks, on the next available frame. Native attack and power events can wake checks sooner. Native Dodge cooldowns and state restrictions remain active.",
        Callback = function(value)return setOption("DodgeReactionMs",value)end,
    })
    controls.DodgeUpdatePhase=section:AddDropdown({
        Name="Auto Dodge Update Timing",Options=phases,Default=config().DodgeUpdatePhase,
        Flag="Allen.Sky.DodgeUpdatePhase",
        Tooltip="Choose the periodic threat-check phase. Also applies while Full Auto Combat manages Auto Dodge. Native event wakes and cooldowns stay unchanged.",
        Callback=function(value)return setOption("DodgeUpdatePhase",value)end,
    })
    section:AddLabel("PreRender: before drawing.\nPreSimulation: before physics.\nPostSimulation: after physics.\nHeartbeat: general updates after physics (default).")
    controls.Sync = sync
    sync()
    return controls
end
