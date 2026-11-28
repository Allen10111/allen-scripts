-- Shared, opt-in presence UI. Only lists participating players in this server.
return function(ui,library)
 local Players=game:GetService("Players")
 local Http=game:GetService("HttpService")
 local LP=Players.LocalPlayer
 local env=getgenv()
 if env.__ALLEN_SCRIPT_USERS then env.__ALLEN_SCRIPT_USERS:Destroy() end
 local P={Enabled=false,Destroyed=false,Status="Service not configured",Users={},Generation=0}
 env.__ALLEN_SCRIPT_USERS=P
 local endpoint=""
 local session=Http:GenerateGUID(false)
 local transport=request or http_request or (syn and syn.request)
 local page=ui:CreateTab({Name="Script Users",Icon="users"})
 page.RightCol.Frame.Visible=false;page.LeftCol.Frame.Size=UDim2.new(1,0,0,0)
 local section=page:Column("left"):CreateSection({Name="Online in this server",Icon="users"})
 section:AddLabel("Turn on Show me online to share your Roblox user ID and server ID with the presence service and other participating users.")
 section:AddLabel("Only users who opt in are listed. Presence is self-reported.")
 section:AddStat({Name="Connection",Get=function()return P.Status end})
 section:AddStat({Name="Script users",Get=function()return tostring(#P.Users)end})
 local names=section:AddLabel("Service not configured")
 local function show(text)names:Set(text)end
 local function roster(ids)
  local result,seen={},{}
  for _,id in ipairs(ids)do
   if type(id)=="number" and not seen[id] then
    local player=Players:GetPlayerByUserId(id)
    if player then
     seen[id]=true;result[#result+1]=player
    end
   end
  end
  table.sort(result,function(a,b)return a.Name:lower()<b.Name:lower()end)
  P.Users=result
  local lines={}
  for _,player in ipairs(result)do
   lines[#lines+1]=player.DisplayName.." (@"..player.Name..")"..(player==LP and " · you" or "")
  end
  local text=table.concat(lines,"\n")
  text=text:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
  show(#result>0 and text or "No participating script users found in this server")
 end
 local function send(action,token)
  if endpoint=="" or type(transport)~="function" or game.JobId=="" then return nil end
  local ok,response=pcall(transport,{Url=endpoint.."/v1/presence",Method="POST",Headers={["Content-Type"]="application/json"},
   Body=Http:JSONEncode({action=action,gameId=game.GameId,placeId=game.PlaceId,jobId=game.JobId,userId=LP.UserId,session=token}),Timeout=10})
  if not ok or type(response)~="table" or response.StatusCode~=200 then return nil end
  local good,value=pcall(Http.JSONDecode,Http,response.Body)
  if good and type(value)=="table" and type(value.users)=="table" then return value.users end
 end
 local toggle
 function P:SetEnabled(value)
  if self.Destroyed then return end
  value=value==true
  if self.Enabled==value then return end
  if value then session=Http:GenerateGUID(false)end
  local token=session
  self.Generation+=1;local generation=self.Generation
  self.Enabled=value
  if not value then
   self.Users={};self.Status="Offline";show("Online sharing is off")
   task.spawn(function()send("leave",token)end)
   return
  end
  self.Status="Connecting…"
  task.spawn(function()
   if endpoint=="" then
    local ok,config=pcall(function()
     return assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/Allen10111/allen-scripts/main/ui/presence_config.lua?t="..os.time()),"AllenScripts/PresenceConfig"))()
    end)
    if ok and type(config)=="table" and type(config.Endpoint)=="string" and config.Endpoint:match("^https://[%w%.%-]+/?$") then endpoint=config.Endpoint:gsub("/$","") end
   end
   if self.Destroyed or generation~=self.Generation then return end
   if endpoint=="" or type(transport)~="function" or game.JobId=="" then
    self.Enabled=false
    self.Status=endpoint=="" and "Service not configured" or type(transport)~="function" and "HTTP requests unavailable" or "Live server required"
    show(self.Status);toggle:Set(false,true)
    ui:Notify({Title="Script Users",Text=self.Status,Type="warning",Sound=false});return
   end
   local retry=20
   while self.Enabled and not self.Destroyed and generation==self.Generation do
    local ids=send("heartbeat",token)
    if self.Destroyed or not self.Enabled or generation~=self.Generation then
     send("leave",token);return
    end
    if ids then self.Status="Online · updates every 20s";roster(ids);retry=20
    else self.Status="Connection lost · retrying";self.Users={};show("Presence unavailable");retry=math.min(retry*2,60) end
    local untilTime=os.clock()+retry
    repeat task.wait(.25) until os.clock()>=untilTime or self.Destroyed or not self.Enabled or generation~=self.Generation
   end
  end)
 end
 toggle=section:AddToggle({Name="Show me online",Default=false,NoConfig=true,NoFastMenu=true,Callback=function(v)P:SetEnabled(v)end})
 function P:Destroy()
  if self.Destroyed then return end
  self:SetEnabled(false);self.Destroyed=true
  if self.PlayerRemoving then self.PlayerRemoving:Disconnect()end
  if env.__ALLEN_SCRIPT_USERS==self then env.__ALLEN_SCRIPT_USERS=nil end
 end
 P.PlayerRemoving=Players.PlayerRemoving:Connect(function(player)
  local ids={};for _,listed in ipairs(P.Users)do if listed~=player then ids[#ids+1]=listed.UserId end end
  if P.Enabled then roster(ids)end
 end)
 library:OnUnload(function()P:Destroy()end)
 show("Online sharing is off · service not configured")
 return P
end
