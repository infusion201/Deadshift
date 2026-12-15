local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local CAS=game:GetService("ContextActionService")
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local p=Players.LocalPlayer;local root=RS:WaitForChild("CombatAlpha");local remote=root.Action
local gui=Instance.new("ScreenGui");gui.Name="CombatAlphaHUD";gui.ResetOnSpawn=false;gui.Parent=p:WaitForChild("PlayerGui")
local function label(name,size,pos,text)
    local l=Instance.new("TextLabel");l.Name=name;l.Size=size;l.Position=pos;l.BackgroundColor3=Color3.fromRGB(22,25,33);l.BackgroundTransparency=.2;l.TextColor3=Color3.fromRGB(240,242,247);l.Font=Enum.Font.GothamBold;l.TextSize=16;l.Text=text;l.Parent=gui;return l
end
local status=label("Status",UDim2.new(.6,0,0,38),UDim2.new(.2,0,0,15),"Waiting")
local info=label("Info",UDim2.new(.8,0,0,32),UDim2.new(.1,0,1,-40),"Vector")
local notice=label("Notice",UDim2.new(.4,0,0,30),UDim2.new(.3,0,.7,0),"");notice.Visible=false
local dot=label("Crosshair",UDim2.fromOffset(6,6),UDim2.new(.5,-3,.5,-3),"");dot.BackgroundColor3=Color3.new(1,1,1);dot.BackgroundTransparency=0
local guard=false;local firing=false;local jumping=false;local lastFire=0;local lastWall=0
local function aim()
    local cam=workspace.CurrentCamera;local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");if not cam or not r then return Vector3.new(0,0,-1) end
    local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
    local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={c}
    local hit=workspace:Raycast(ray.Origin,ray.Direction*250,rp);local dest=hit and hit.Position or ray.Origin+ray.Direction*250
    local dir=dest-(r.Position+Vector3.new(0,1.5,0));return dir.Magnitude>0.01 and dir.Unit or ray.Direction
end
local function send(action,a,b) remote:FireServer(action,a,b) end
local function attack(right)
    if guard then return end
    if p:GetAttribute("Stance") or p:GetAttribute("Weapon")=="Knife" then
        local d=right and "Right" or "Left"
        if UIS:IsKeyDown(Enum.KeyCode.W) then d="High" elseif UIS:IsKeyDown(Enum.KeyCode.S) then d="Low" end
        send("Melee",aim(),d)
    elseif not right then send("Shoot",aim()) end
end
local function bind(name,keys,fn,touch,pos)
    CAS:BindAction(name,function(_,s) return fn(s) or Enum.ContextActionResult.Sink end,touch,table.unpack(keys));CAS:SetTitle(name,name)
    if pos then CAS:SetPosition(name,pos) end
end
local function once(fn) return function(s) if s==Enum.UserInputState.Begin then fn() end end end
bind("Attack",{Enum.UserInputType.MouseButton1},function(s) if s==Enum.UserInputState.Begin then firing=not p:GetAttribute("Stance") and p:GetAttribute("Weapon")~="Knife";attack(false) elseif s==Enum.UserInputState.End or s==Enum.UserInputState.Cancel then firing=false end end,true,UDim2.new(1,-85,1,-150))
bind("Kick",{Enum.UserInputType.MouseButton2},function(s) if s==Enum.UserInputState.Begin and (p:GetAttribute("Stance") or p:GetAttribute("Weapon")=="Knife") then attack(true) end;return Enum.ContextActionResult.Pass end,true,UDim2.new(1,-160,1,-150))
bind("Dash",{Enum.KeyCode.Q},once(function() local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local d=h and h.MoveDirection or Vector3.zero;send("Dash",d.Magnitude>.1 and d or aim()) end),true,UDim2.new(1,-85,1,-225))
bind("Stance",{Enum.KeyCode.C},once(function() send("Stance") end),true,UDim2.new(1,-160,1,-225))
bind("Gun",{Enum.KeyCode.One},once(function() send("Equip","Gun") end),true,UDim2.new(1,-235,1,-150))
bind("Knife",{Enum.KeyCode.Two},once(function() send("Equip","Knife") end),true,UDim2.new(1,-235,1,-225))
bind("Reload",{Enum.KeyCode.R},once(function() send("Reload") end),true,UDim2.new(1,-85,1,-300))
for i,k in ipairs({"Z","X","V"}) do bind(k,{Enum.KeyCode[k]},once(function() send("Power",aim(),k) end),true,UDim2.new(1,-85-(i-1)*75,1,-375)) end
bind("Rifle",{Enum.KeyCode.Five},once(function() send("GunSelect","Rifle") end),false)
bind("Shotgun",{Enum.KeyCode.Six},once(function() send("GunSelect","Shotgun") end),false)
bind("Feint",{Enum.KeyCode.E},once(function() send("Feint") end),true,UDim2.new(1,-160,1,-300))
local power = Instance.new("TextButton")
power.Name = "PowerSelect"
power.Size = UDim2.fromOffset(110, 34)
power.Position = UDim2.fromOffset(12, 62)
power.BackgroundColor3 = Color3.fromRGB(22, 25, 33)
power.TextColor3 = Color3.fromRGB(240, 242, 247)
power.Text = "Select Vector"
power.Parent = gui
power.Activated:Connect(function() send("PowerSelect", "Vector") end)
local keys={W="High",A="Left",S="Low",D="Right"}
local function clearGuard() guard=false;send("Guard","None") end
bind("Guard",{Enum.KeyCode.F},function(s) if s==Enum.UserInputState.Begin then guard=true;send("Guard","High") elseif s==Enum.UserInputState.End or s==Enum.UserInputState.Cancel then clearGuard() end end,false)
for k,d in pairs(keys) do
    CAS:BindActionAtPriority("Guard"..k,function(_,s) if not guard then return Enum.ContextActionResult.Pass end;if s==Enum.UserInputState.Begin then send("Guard",d) end;return Enum.ContextActionResult.Sink end,false,3000,Enum.KeyCode[k])
end
if UIS.TouchEnabled then
    for i,d in ipairs({"High","Low"}) do bind("Hit "..d,{},once(function() if not guard and (p:GetAttribute("Stance") or p:GetAttribute("Weapon")=="Knife") then send("Melee",aim(),d) end end),true,UDim2.new(1,-85-(i-1)*75,1,-450)) end
    for i,d in ipairs({"Left","High","Low","Right"}) do
        bind("Block "..d,{},function(s) if s==Enum.UserInputState.Begin then guard=true;send("Guard",d) elseif s==Enum.UserInputState.End or s==Enum.UserInputState.Cancel then clearGuard() end end,true,UDim2.new(.12,(i-1)*58,1,-105))
    end
end
UIS.InputBegan:Connect(function(input,gp) if not gp and input.KeyCode==Enum.KeyCode.Space then jumping=true end end)
UIS.InputEnded:Connect(function(input) if input.KeyCode==Enum.KeyCode.Space then jumping=false end end)
local function update()
    power.Visible = root:GetAttribute("RoundActive") ~= true
    power.Text = p:GetAttribute("Power") == "Vector" and "Vector selected" or "Select Vector"

    status.Text=string.format("%s   |   BLUE %s : %s RED",root:GetAttribute("Status") or "Waiting",root:GetAttribute("BlueScore") or 0,root:GetAttribute("RedScore") or 0)
    local dash=math.max(0,2-(workspace:GetServerTimeNow()-(p:GetAttribute("DashTime") or 0)))
    info.Text=string.format("VECTOR   |   %s   |   Ammo %s   |   Dash %.1fs   |   Guard %s (%d)",p:GetAttribute("Stance") and "Martial Arts" or p:GetAttribute("Weapon") or "Gun",p:GetAttribute("Ammo") or 0,dash,p:GetAttribute("Guard") or "",p:GetAttribute("GuardStamina") or 100)
end
Run.RenderStepped:Connect(function()
    update();local now=os.clock()
    if firing and now-lastFire>.12 then lastFire=now;if not guard and not p:GetAttribute("Stance") and p:GetAttribute("Weapon")~="Knife" then send("Shoot",aim()) end end
    local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
    if (jumping or (UIS.TouchEnabled and h and h.Jump)) and now-lastWall>.15 then lastWall=now;send("Wall",aim()) end
end)
local function fx(pos,color,size)
    local part=Instance.new("Part");part.Shape=Enum.PartType.Ball;part.Size=Vector3.one*size;part.Material=Enum.Material.Neon;part.Color=color;part.Transparency=.35;part.CanCollide=false;part.CanQuery=false;part.Anchored=true;part.Position=pos;part.Parent=workspace;Debris:AddItem(part,.18)
end
remote.OnClientEvent:Connect(function(kind,a,b)
    if kind=="Notice" then notice.Text=a;notice.Visible=true;task.delay(.65,function() notice.Visible=false end)
    elseif kind=="PowerFX" then fx(a,Color3.fromRGB(65,165,255),5)
    elseif kind=="Shot" then fx(a+b*3,Color3.fromRGB(255,212,100),.65) end
end)
local function watch(other)
    local function refresh()
        local c=other.Character;local head=c and c:FindFirstChild("Head");if not head then return end
        local bill=head:FindFirstChild("AttackTell") or Instance.new("BillboardGui");bill.Name="AttackTell";bill.Size=UDim2.fromOffset(130,30);bill.StudsOffset=Vector3.new(0,3,0);bill.AlwaysOnTop=false;bill.Parent=head
        local txt=bill:FindFirstChild("Text") or Instance.new("TextLabel");txt.Name="Text";txt.Size=UDim2.fromScale(1,1);txt.BackgroundTransparency=1;txt.TextColor3=Color3.fromRGB(255,145,70);txt.TextStrokeTransparency=0;txt.TextScaled=true;txt.Font=Enum.Font.GothamBold;txt.Parent=bill;txt.Text=other:GetAttribute("AttackDirection") or ""
    end
    if other~=p then other:GetAttributeChangedSignal("AttackDirection"):Connect(refresh);other.CharacterAdded:Connect(function() task.wait(.2);refresh() end);refresh() end
end
for _,o in ipairs(Players:GetPlayers()) do watch(o) end;Players.PlayerAdded:Connect(watch)
