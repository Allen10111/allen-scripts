-- Allen Scripts | Ink Game PvP Dash to Opponent
-- G or the touch button: click once to attack, then dash toward the target.
-- Camera-free: steers a fresh native dash mover toward the nearest opponent.
-- No teleportation, cooldown bypass, Luarmor, or remote replay.
local options=...
if type(options)~="table" then options={} end
assert(game.GameId == 7008097940, "Open Ink Game to use Dash to Opponent")
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
assert(Input.KeyboardEnabled and Input.MouseEnabled and not Input.TouchEnabled
    and not GuiService:IsTenFootInterface(),"Dash + Attack is PC only")
local LP = Players.LocalPlayer
local env = getgenv and getgenv() or _G
if env.__ALLEN_SIDE_DASH then env.__ALLEN_SIDE_DASH:Destroy() end
if env.__ALLEN_TARGET_DASH then env.__ALLEN_TARGET_DASH:Destroy() end
local settings=env.__ALLEN_TARGET_DASH_CONFIG
if type(settings)~="table" then settings={Key="G"};env.__ALLEN_TARGET_DASH_CONFIG=settings end
local initialKey=Enum.KeyCode.G
if settings.Key=="" then initialKey=nil
elseif type(settings.Key)=="string" then
    local ok,key=pcall(function()return Enum.KeyCode[settings.Key]end)
    if ok and key and key~=Enum.KeyCode.Unknown then initialKey=key end
end
local S = {Destroyed=false, Busy=false, Enabled=not options.HubOnly, HubOnly=options.HubOnly==true,
    Range=70, AttacksRequested=0, ClickGuardUntil=0, Keybind=initialKey, CapturingKey=false, BindGuardUntil=0,
    Version="target-dash-pc-keybind-1", LastRequest=-math.huge, Connections={}}
env.__ALLEN_TARGET_DASH = S
local gui = Instance.new("ScreenGui")
gui.Name="AllenTargetDash"; gui.ResetOnSpawn=false
gui.Parent=LP:WaitForChild("PlayerGui")
gui.Enabled=not S.HubOnly
S.Gui=gui
local button=Instance.new("TextButton")
button.Name="Dash"; button.Size=UDim2.fromOffset(176,46)
button.Position=UDim2.new(1,-194,.62,0)
button.BackgroundColor3=Color3.fromRGB(31,29,48)
button.TextColor3=Color3.fromRGB(242,240,255)
button.Font=Enum.Font.GothamBold;button.TextSize=14
button.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=button
local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(150,120,255);stroke.Parent=button
local marker=Instance.new("Highlight")
marker.Name="AllenDashTarget";marker.FillTransparency=1
marker.OutlineColor=Color3.fromRGB(175,145,255)
marker.DepthMode=Enum.HighlightDepthMode.Occluded;marker.Parent=gui
local lease, messageUntil
local bindButton=Instance.new("TextButton")
bindButton.Name="Keybind";bindButton.Size=UDim2.fromOffset(176,28)
bindButton.Position=UDim2.new(1,-194,.62,50)
bindButton.BackgroundColor3=Color3.fromRGB(31,29,48)
bindButton.TextColor3=button.TextColor3;bindButton.Font=Enum.Font.Gotham;bindButton.TextSize=12
bindButton.Parent=gui
local bindCorner=Instance.new("UICorner");bindCorner.CornerRadius=UDim.new(0,8);bindCorner.Parent=bindButton
local function refreshLabels()
    local name=S.Keybind and S.Keybind.Name or "Unbound"
    if not messageUntil then button.Text="DASH + ATTACK ["..name.."]" end
    bindButton.Text=S.CapturingKey and "Press a key · Esc cancels" or "Change keybind: "..name
end
function S:SetKeybind(key)
    if key~=nil and (typeof(key)~="EnumItem" or key.EnumType~=Enum.KeyCode
        or key==Enum.KeyCode.Unknown or key==Enum.KeyCode.Escape
        or key.Name:match("^Button") or key.Name:match("^DPad") or key.Name:match("^Thumbstick")) then
        return false,"Choose a keyboard key"
    end
    self.Keybind=key;settings.Key=key and key.Name or ""
    self.BindGuardUntil=os.clock()+.25
    refreshLabels()
    return true
end
if S.Keybind then
    local valid=S:SetKeybind(S.Keybind)
    if not valid then S:SetKeybind(Enum.KeyCode.G) end
end
refreshLabels()
local function status(text)
    button.Text=text
    messageUntil=os.clock()+1.25
end
local function targetDirection(toward)
    local offset=Vector3.new(toward.X,0,toward.Z)
    if offset.Magnitude<.001 then return nil end
    return offset.Unit
end
local function redirectedVelocity(velocity,offset)
    local flat=Vector3.new(offset.X,0,offset.Z)
    if flat.Magnitude<.001 then return nil end
    local speed=Vector3.new(velocity.X,0,velocity.Z).Magnitude
    return flat.Unit*speed+Vector3.new(0,velocity.Y,0)
end
local function referenceAttachment(mover)
    if mover.RelativeTo==Enum.ActuatorRelativeTo.Attachment0 then return mover.Attachment0 end
    if mover.RelativeTo==Enum.ActuatorRelativeTo.Attachment1 then return mover.Attachment1 end
end
local function moverVelocity(mover)
    if mover:IsA("BodyVelocity") then return mover.Velocity end
    if not mover:IsA("LinearVelocity") or mover.VelocityConstraintMode~=Enum.VelocityConstraintMode.Vector then return nil end
    local vector=mover.VectorVelocity
    if mover.RelativeTo==Enum.ActuatorRelativeTo.World then return vector end
    local attachment=referenceAttachment(mover)
    if attachment then return attachment.WorldCFrame:VectorToWorldSpace(vector) end
end
local function setMoverVelocity(mover,velocity)
    if mover:IsA("BodyVelocity") then mover.Velocity=velocity;return end
    if mover.RelativeTo==Enum.ActuatorRelativeTo.World then mover.VectorVelocity=velocity;return end
    local attachment=referenceAttachment(mover)
    if attachment then mover.VectorVelocity=attachment.WorldCFrame:VectorToObjectSpace(velocity) end
end
local function infoFor(character)
    local controller=character:FindFirstChild("DashRequest") or character:FindFirstChild("Main")
    local event=controller and controller:FindFirstChild("Info")
    if event and event:IsA("BindableEvent") then return event end
    for index,child in ipairs(character:GetChildren()) do
        if index>48 then break end
        if child:IsA("LocalScript") or child:IsA("Script") then
            event=child:FindFirstChild("Info")
            if event and event:IsA("BindableEvent") then return event end
        end
    end
end
local function clearClickPoint(point)
    for _,object in ipairs(gui.Parent:GetGuiObjectsAtPosition(point.X,point.Y)) do
        if object.Visible and (object.Active or object:IsA("GuiButton") or object:IsA("TextBox")) then return false end
    end
    return true
end
local function clickAttack()
    if S.Destroyed or not S.Enabled or os.clock()<S.ClickGuardUntil then return false end
    if Input:GetFocusedTextBox() or game:GetService("GuiService").MenuIsOpen then return false end
    local windowActive=isrbxactive or iswindowactive
    if type(windowActive)=="function" then
        local checked,active=pcall(windowActive)
        if not checked or not active then return false end
    end
    -- Guard both input handlers against an injected click activating our UI.
    S.ClickGuardUntil=os.clock()+.15
    local mouseClick=mouse1click or env.mouse1click
    local mouse=Input:GetMouseLocation()
    local ok,err
    if type(mouseClick)=="function" and clearClickPoint(mouse) then
        ok,err=pcall(mouseClick)
    else
        -- A physical click on our button must be replayed in the game view,
        -- not on the same button. The camera is left untouched.
        local camera=workspace.CurrentCamera
        if not camera then return false end
        local size=camera.ViewportSize
        local point
        for _,fraction in ipairs({Vector2.new(.5,.55),Vector2.new(.4,.55),Vector2.new(.6,.55)}) do
            local candidate=Vector2.new(math.floor(size.X*fraction.X),math.floor(size.Y*fraction.Y))
            if clearClickPoint(candidate) then point=candidate;break end
        end
        if not point then warn("[Allen Target Dash] No clear game-view point for the attack click");return false end
        local virtualInput=game:GetService("VirtualInputManager")
        ok,err=pcall(virtualInput.SendMouseButtonEvent,virtualInput,point.X,point.Y,0,true,game,0)
        -- Always attempt release, including after a failed/partial press.
        local released,releaseError=pcall(virtualInput.SendMouseButtonEvent,virtualInput,point.X,point.Y,0,false,game,0)
        if not released then ok=false;err=releaseError end
    end
    if ok then S.AttacksRequested+=1 else warn("[Allen Target Dash] Attack click failed: "..tostring(err)) end
    return ok
end
local function selectTarget(root)
    local best,bestScore
    for _,player in ipairs(Players:GetPlayers()) do
        local c=player~=LP and player.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        local r=c and c:FindFirstChild("HumanoidRootPart")
        if r and h and h.Health>0 and not c:FindFirstChild("Dead") and not c:FindFirstChildOfClass("ForceField") then
            local distance=(r.Position-root.Position).Magnitude
            if distance<=S.Range and distance>3 then
                local score=distance
                if not bestScore or score<bestScore then best,bestScore=c,score end
            end
        end
    end
    return best
end
local function releaseInput(current)
    if current.InputReleased then return end
    current.InputReleased=true
    Run:UnbindFromRenderStep("AllenTargetDashInput")
    if current.ChangedController and rawget(shared,"controllerpressed")==true then
        rawset(shared,"controllerpressed",current.PreviousControllerPressed)
    end
    if current.Humanoid.Parent and LP.Character==current.Character
        and (current.Humanoid.MoveDirection-current.ForcedDirection).Magnitude<=.2 then
        current.Humanoid:Move(current.ResumeDirection or Vector3.zero,false)
    end
end
local function finish()
    if not lease then return end
    local current=lease;lease=nil
    releaseInput(current)
    if current.Steering then current.Steering:Disconnect() end
    if current.ChildAdded then current.ChildAdded:Disconnect() end
    S.Busy=false;S.Target=nil
    if not messageUntil or os.clock()>=messageUntil then messageUntil=nil;refreshLabels() end
end
function S:SetEnabled(value)
    if self.Destroyed then return end
    self.Enabled=value==true
    if not self.Enabled then self.CapturingKey=false;finish();marker.Adornee=nil;refreshLabels() end
end
function S:GetSnapshot()
    return {Enabled=self.Enabled,Busy=self.Busy,Keybind=self.Keybind and self.Keybind.Name or "Unbound",
        AttacksRequested=self.AttacksRequested,Status=self.Enabled and "Ready" or "Off"}
end
function S:Dash()
    if self.Destroyed or not self.Enabled or self.Busy or self.CapturingKey or Input:GetFocusedTextBox()
        or os.clock()<self.BindGuardUntil or os.clock()<self.ClickGuardUntil then return end
    local character=LP.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    local root=character and character:FindFirstChild("HumanoidRootPart")
    if not root or not humanoid or humanoid.Health<=0 then return end
    local defense=env.__INK_GAME_AUTO_DODGE
    if defense and defense.Enabled and (defense.AttemptPending or defense.DirectionLease) then return end
    if character:GetAttribute("AllenAutoStop") or env.__ALLEN_INK_AUTO_STOP and env.__ALLEN_INK_AUTO_STOP.Stopping then return end
    clickAttack()
    if os.clock()-self.LastRequest<1.5 then status("DASH COOLDOWN");return end
    local target=selectTarget(root)
    local targetRoot=target and target:FindFirstChild("HumanoidRootPart")
    local event=infoFor(character)
    if not targetRoot then status("NO TARGET");return end
    if not event then status("DASH NOT AVAILABLE");return end
    local offset=targetRoot.Position-root.Position
    local flat=Vector3.new(offset.X,0,offset.Z)
    if flat.Magnitude<3 then return end
    local direction=targetDirection(flat)
    if not direction then return end
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
    params.RespectCanCollide=true
    params.FilterDescendantsInstances={character,target}
    if workspace:Raycast(root.Position,flat,params) then status("PATH BLOCKED");return end
    self.LastRequest=os.clock();self.Busy=true
    self.Target=target
    local existing={}
    for _,child in ipairs(root:GetChildren()) do existing[child]=true end
    lease={Humanoid=humanoid,Character=character,ResumeDirection=humanoid.MoveDirection,
        BeforeRecentDash=character:GetAttribute("RecentDash"),RequestedAt=os.clock(),Expires=os.clock()+.7,
        Candidates={},Mover=nil,Reached=false,ForcedDirection=direction,
        PreviousControllerPressed=rawget(shared,"controllerpressed"),ChangedController=false,InputReleased=false}
    local active=lease
    local function observeMover(object)
        if object.Parent==root and not existing[object]
            and (object:IsA("BodyVelocity") or object:IsA("LinearVelocity")) then
            active.Candidates[#active.Candidates+1]=object
        end
    end
    local function steerInput()
        if not lease then return end
        if os.clock()-active.RequestedAt>.1 then
            releaseInput(active);return
        end
        lease.ResumeDirection=humanoid.MoveDirection
        humanoid:Move(direction,false)
    end
    local function steerMover()
        if lease~=active then return end
        local now=os.clock()
        local targetHumanoid=target:FindFirstChildOfClass("Humanoid")
        local defenseNow=env.__INK_GAME_AUTO_DODGE
        local stun=character:FindFirstChild("Stun")
        local cancelled=character:FindFirstChild("Dead") or stun and not (
            stun:GetAttribute("InStartup") or stun:GetAttribute("IgnoreDashCancel") or stun:GetAttribute("CanDash"))
        if now>=active.Expires or LP.Character~=character or humanoid.Health<=0
            or root.Parent~=character or targetRoot.Parent~=target
            or target:FindFirstChild("HumanoidRootPart")~=targetRoot
            or not targetHumanoid or targetHumanoid.Health<=0
            or cancelled or character:FindFirstChild("DisableDash")
            or character:GetAttribute("AllenAutoStop")
            or defenseNow and defenseNow.Enabled and (defenseNow.AttemptPending or defenseNow.DirectionLease) then
            finish();return
        end
        if not active.Mover then
            local recent=character:GetAttribute("RecentDash")
            if type(recent)=="number" and recent~=active.BeforeRecentDash then
                for _,candidate in ipairs(active.Candidates) do
                    if candidate.Parent==root and moverVelocity(candidate) then active.Mover=candidate;break end
                end
            end
            if not active.Mover then
                if now-active.RequestedAt>.18 then status("NATIVE DASH NOT READY");finish() end
                return
            end
        end
        local mover=active.Mover
        if mover.Parent~=root then finish();return end
        local velocity=moverVelocity(mover)
        if not velocity then finish();return end
        local toward=targetRoot.Position-root.Position
        local horizontal=Vector3.new(toward.X,0,toward.Z)
        local distance=horizontal.Magnitude
        local speed=Vector3.new(velocity.X,0,velocity.Z).Magnitude
        if distance<=3 or active.Reached then
            -- Keep the native lifetime/vertical component; stop chasing once
            -- close enough so a crossing target cannot cause an orbit.
            active.Reached=true
            setMoverVelocity(mover,Vector3.new(0,velocity.Y,0));return
        end
        if speed>350 or math.abs(velocity.Y)>100 then finish();return end
        local blocked=workspace:Raycast(root.Position,horizontal.Unit*math.min(distance,4),params)
        if blocked then
            setMoverVelocity(mover,Vector3.new(0,velocity.Y,0))
            active.Reached=true
            status("PATH BLOCKED");return
        end
        local redirected=redirectedVelocity(velocity,horizontal)
        if redirected then setMoverVelocity(mover,redirected) end
    end
    local ok,err=pcall(function()
        active.ChildAdded=root.ChildAdded:Connect(observeMover)
        active.Steering=(Run.PreSimulation or Run.Heartbeat):Connect(function()
            local success,message=pcall(steerMover)
            if not success then finish();warn("[Allen Target Dash] "..tostring(message)) end
        end)
        Run:BindToRenderStep("AllenTargetDashInput",Enum.RenderPriority.Camera.Value+1,steerInput)
        if active.PreviousControllerPressed~=true then
            rawset(shared,"controllerpressed",true);active.ChangedController=true
        end
        humanoid:Move(direction,false)
        event:Fire({Dashing=true})
        event:Fire({DashingReleased=true})
        -- Catch a synchronous native mover created before ChildAdded resumes.
        for _,child in ipairs(root:GetChildren()) do observeMover(child) end
    end)
    if not ok then finish();warn("[Allen Target Dash] "..tostring(err)) end
end
S.Connections[#S.Connections+1]=Input.InputBegan:Connect(function(key,processed)
    if S.CapturingKey then
        if key.UserInputType==Enum.UserInputType.Keyboard then
            if key.KeyCode~=Enum.KeyCode.Escape then
                if key.KeyCode==Enum.KeyCode.Backspace then S:SetKeybind(nil)
                else S:SetKeybind(key.KeyCode) end
            end
            S.CapturingKey=false;S.BindGuardUntil=os.clock()+.25;refreshLabels()
        end
        return
    end
    if not processed and not Input:GetFocusedTextBox() and key.KeyCode==S.Keybind then S:Dash() end
end)
S.Connections[#S.Connections+1]=button.Activated:Connect(function()S:Dash()end)
S.Connections[#S.Connections+1]=bindButton.Activated:Connect(function()
    if S.Destroyed then return end
    S.CapturingKey=true;refreshLabels()
end)
local accumulator=0
S.Connections[#S.Connections+1]=Run.Heartbeat:Connect(function(dt)
    accumulator+=dt;if accumulator<.15 then return end;accumulator=0
    if not S.Enabled then marker.Adornee=nil;return end
    local c=LP.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
    marker.Adornee=S.Target or root and selectTarget(root) or nil
    if messageUntil and os.clock()>=messageUntil then
        messageUntil=nil;refreshLabels()
    end
end)
function S:Destroy()
    if self.Destroyed then return end
    self.Destroyed=true;self.Enabled=false;self.CapturingKey=false;finish()
    for _,connection in ipairs(self.Connections)do connection:Disconnect()end
    gui:Destroy()
    if env.__ALLEN_TARGET_DASH==self then env.__ALLEN_TARGET_DASH=nil end
end
print("[Allen Target Dash] PC-only Dash + Attack loaded. Change the keyboard bind in settings; default G.")
return S
