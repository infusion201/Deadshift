-- Run once in Roblox Studio Command Bar (Edit mode, not Play mode).
local RS=game:GetService("ReplicatedStorage")
local SS=game:GetService("ServerStorage")
local SSS=game:GetService("ServerScriptService")
local SPS=game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
assert(not game:GetService("RunService"):IsRunning(), "Run the Deadshift installer in Studio Edit mode.")
local slots = {
    {RS, "CombatAlpha"}, {SS, "CombatAlphaMaps"}, {SSS, "CombatAlphaServer"},
    {SPS, "CombatAlphaClient"}, {workspace, "CombatAlphaPreview"},
}
for _, slot in slots do
    local existing = slot[1]:FindFirstChild(slot[2])
    assert(not existing or existing:GetAttribute("DeadshiftManaged") == true,
        "Deadshift installation stopped at existing object: " .. slot[1]:GetFullName() .. "." .. slot[2])
end
assert(not workspace:FindFirstChild("ActiveCombatArena"),
    "Deadshift installation stopped because ActiveCombatArena is already present.")
local root=Instance.new("Folder");root.Name="CombatAlpha"
local re=Instance.new("RemoteEvent");re.Name="Action";re.Parent=root
local maps=Instance.new("Folder");maps.Name="CombatAlphaMaps"
local palette={floor=Color3.fromRGB(68,72,76),wall=Color3.fromRGB(89,95,99),cover=Color3.fromRGB(46,51,56),trim=Color3.fromRGB(122,123,111),blue=Color3.fromRGB(65,107,140),red=Color3.fromRGB(143,76,69)}
local function part(parent,name,size,cf,color,mat)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=mat or Enum.Material.Concrete;p.Anchored=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function map(name,w,l,medium)
    local m=Instance.new("Model");m.Name=name;m.Parent=maps
    local function add(n,s,x,y,z,c,mat) return part(m,n,s,CFrame.new(x,y,z),c,mat) end
    add("Floor",Vector3.new(w,2,l),0,-1,0,palette.floor)
    for _,side in ipairs({-1,1}) do
        local wall=add("WallRunLane",Vector3.new(2,18,l-8),side*(w/2-1),9,0,palette.wall);wall:SetAttribute("WallRunnable",true)
        add("EndWall",Vector3.new(w,18,2),0,9,side*(l/2-1),palette.wall)
        add("SideTrim",Vector3.new(1,0.15,l-10),side*(w/2-3),.08,0,palette.trim,Enum.Material.Metal)
        add("SpawnStripe",Vector3.new(w-10,.12,4),0,.07,side*(l/2-8),side==1 and palette.blue or palette.red,Enum.Material.Metal)
        for _,side2 in ipairs({-1,1}) do
            add("Cover",Vector3.new(medium and 17 or 9,7,medium and 10 or 7),side2*w*.25,3.5,side*l*.23,palette.cover,Enum.Material.Metal)
        end
    end
    add("CenterDeck",Vector3.new(medium and 30 or 15,3,medium and 22 or 12),0,1.5,0,palette.wall,Enum.Material.Metal)
    for _,side in ipairs({-1,1}) do
        for i=1,3 do add("Stair",Vector3.new(12, i,3),0,i/2,side*((medium and 11 or 6)+(4-i)*3-1.5),palette.wall,Enum.Material.Metal) end
    end
    if medium then
        for _,x in ipairs({-32,32}) do
            local wall=add("InteriorRunWall",Vector3.new(2,11,25),x,5.5,0,palette.wall);wall:SetAttribute("WallRunnable",true)
            add("Cover",Vector3.new(11,5,9),x,2.5,25,palette.cover,Enum.Material.Metal)
            add("Cover",Vector3.new(11,5,9),x,2.5,-25,palette.cover,Enum.Material.Metal)
        end
    end
    local sp=Instance.new("Folder");sp.Name="Spawns";sp.Parent=m
    for _,entry in ipairs({{"Blue",1},{"Red",-1}}) do
        for i=1,4 do
            local x=(i-2.5)*(medium and 12 or 6);if not medium and i==1 then x=0 end;local z=entry[2]*(l/2-8)
            local marker=part(sp,entry[1]..i,Vector3.new(3,.1,3),CFrame.lookAt(Vector3.new(x,.1,z),Vector3.new(x,.1,0)),entry[1]=="Blue" and palette.blue or palette.red)
            marker.Transparency=1;marker.CanCollide=false;marker.CanQuery=false
        end
    end
    return m
end
local duel=map("Warehouse",80,66,false);local medium=map("Industrial District",180,140,true)
local preview=Instance.new("Folder");preview.Name="CombatAlphaPreview"
local a=medium:Clone();a.Parent=preview;local b=duel:Clone();b.Parent=preview;b:PivotTo(b:GetPivot()+Vector3.new(155,0,0))
local config=Instance.new("ModuleScript");config.Name="Config";config.Source=[====[
return {
    Mode = "Duel", -- Duel, Duos, TeamElimination, Training
    Modes = {
        Training = {Training=true, Map="Warehouse"},
        Duel = {PerTeam=1, Map="Warehouse", Wins=5, RoundSeconds=60},
        Duos = {PerTeam=2, Map="Industrial District", Wins=5, RoundSeconds=75},
        TeamElimination = {PerTeam=4, Map="Industrial District", Wins=5, RoundSeconds=90},
    },
    DashCooldown=2, DashSpeed=75, DashDuration=0.18,
    Gun={Rifle={Damage=18, Delay=0.125, Range=180, Magazine=24, Reload=1.6}, Shotgun={Damage=8, Delay=0.8, Range=85, Magazine=5, Reload=2.2}},
    Powers = {
        Vector = {
            Z = {Damage=8, Cooldown=8, Range=18, Startup=0.22, Guard="High"},
            X = {Damage=0, Cooldown=12, Range=32, Startup=0.28, Guard="High"},
            V = {Damage=10, Cooldown=18, Range=18, Startup=0.24, Guard="Right"},
        },
    },
    PowerRoster={"Vector","Voltage","Rupture","Singularity","Sever","Inferno","Glitch","Resonance"},
}
]====];config.Parent=root
local server=Instance.new("Script");server.Name="CombatAlphaServer";server.Source=[====[
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local SS=game:GetService("ServerStorage")
local Teams=game:GetService("Teams")
local Run=game:GetService("RunService")
local root=RS:WaitForChild("CombatAlpha")
local Config=require(root.Config)
local remote=root.Action
local mode=assert(Config.Modes[Config.Mode],"Invalid combat mode")
local maps=SS:WaitForChild("CombatAlphaMaps")
local preview=workspace:FindFirstChild("CombatAlphaPreview")
if preview then preview:Destroy() end
local old=workspace:FindFirstChild("ActiveCombatArena")
if old then old:Destroy() end
local arena=maps[mode.Map]:Clone(); arena.Name="ActiveCombatArena"; arena.Parent=workspace
local function team(name,color)
    local t=Teams:FindFirstChild(name) or Instance.new("Team"); t.Name=name;t.TeamColor=BrickColor.new(color);t.AutoAssignable=false;t.Parent=Teams;return t
end
local blue=team("Blue","Bright blue");local red=team("Red","Bright red")
Players.CharacterAutoLoads=false
local states={};local participants={};local active=false;local matchRunning=false
local scores={Blue=0,Red=0}
local trainingDummy
local function status(msg) root:SetAttribute("RoundActive",active);root:SetAttribute("Status",msg);root:SetAttribute("BlueScore",scores.Blue);root:SetAttribute("RedScore",scores.Red) end
local function state(p)
    if not states[p] then states[p]={gun="Rifle",weapon="Gun",guard=nil,cd={},ammo=24,stance=false} end
    return states[p]
end
local function body(p)
    local c=p:IsA("Model") and p or p.Character; if not c then return end
    local h=c:FindFirstChildOfClass("Humanoid");local r=c:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health>0 then return h,r,c end
end
local function ready(p) return active and participants[p] and body(p)~=nil end
local function cooldown(s,key,seconds)
    local n=os.clock();if (s.cd[key] or 0)>n then return false end;s.cd[key]=n+seconds;return true
end
local function vector(v) return typeof(v)=="Vector3" and v.Magnitude>0.001 and v.Magnitude<100000 and v.X==v.X and v.Y==v.Y and v.Z==v.Z end
local function params(c)
    local r=RaycastParams.new();r.FilterType=Enum.RaycastFilterType.Exclude;r.FilterDescendantsInstances={c};return r
end
local function target(p,dir,range)
    local h,r,c=body(p);if not h then return end
    local hit=workspace:Raycast(r.Position+Vector3.new(0,1.5,0),dir.Unit*range,params(c))
    if not hit then return end
    local model=hit.Instance:FindFirstAncestorOfClass("Model");local victim=model and Players:GetPlayerFromCharacter(model)
    if model and model == trainingDummy then return model end
    if victim and victim.Team~=p.Team and participants[victim] then return victim end
end
local function setGuard(p, s, direction)
    s.guard = direction
    s.guardTime = os.clock()
    p:SetAttribute("Guard", direction or "")
    local h = body(p)
    if h then h.WalkSpeed = direction and 9 or 20 end
end

local function guardMeter(p, s, value)
    s.guardMeter = math.clamp(value, 0, 100)
    p:SetAttribute("GuardStamina", math.floor(s.guardMeter))
end

local function damage(p, v, amount, direction, impulse)
    local vh, vr = body(v)
    local _, ar = body(p)
    if not vh or not ar then return end
    if v == trainingDummy then
        if amount > 0 then vh:TakeDamage(amount) end
        if impulse and vh.Health > 0 then vr.AssemblyLinearVelocity = impulse end
        return
    end
    local vs = state(v)
    local now = os.clock()
    local toAttacker = ar.Position - vr.Position
    if direction and vs.guard == direction and toAttacker.Magnitude > 0
        and vr.CFrame.LookVector:Dot(toAttacker.Unit) > 0.15 then
        local perfect = now - vs.guardTime <= 0.15
        vs.lastBlock = now
        guardMeter(v, vs, vs.guardMeter - (perfect and 8 or 14 + amount))
        if vs.guardMeter == 0 then
            setGuard(v, vs, nil)
            vs.brokenUntil = now + 0.8
            -- Restore enough stamina after the break to defend again.
            remote:FireClient(v, "Notice", "GUARD BROKEN")
        elseif perfect then
            local attacker = state(p)
            attacker.recoveryUntil = now + 0.45
            remote:FireClient(v, "Notice", "PERFECT BLOCK")
        else
            vh:TakeDamage(amount * 0.2)
            remote:FireClient(v, "Notice", "BLOCKED")
        end
        return
    end
    if amount > 0 then vh:TakeDamage(amount) end
    if impulse and vh.Health > 0 and now > vs.ccUntil then
        vs.ccUntil = now + 0.65
        vs.impulseUntil = now + 0.35
        if vr:CanSetNetworkOwnership() then vr:SetNetworkOwner(nil) end
        vr.AssemblyLinearVelocity = impulse
    end
end

local directions = {Left=true, Right=true, High=true, Low=true}

local function beginStrike(p, s, character, direction, startup, feintable, resolve)
    local strike = {feintUntil = feintable and os.clock() + startup * 0.55 or 0}
    s.strike = strike
    p:SetAttribute("AttackDirection", direction)
    task.delay(startup, function()
        if s.strike ~= strike then return end
        s.strike = nil
        if p.Character ~= character or not ready(p) then return end
        p:SetAttribute("AttackDirection", "")
        resolve()
    end)
end

local function reset(p)
    local s=state(p);s.cd={};p:SetAttribute("DashTime",0);s.guard=nil;s.guardTime=0;s.stance=false;s.weapon="Gun";s.ammo=Config.Gun[s.gun].Magazine;s.reload=false;s.ccUntil=0;s.wallUntil=0;s.dashUntil=0;s.strike=nil;s.brokenUntil=0;s.lastBlock=0;s.recoveryUntil=0;s.impulseUntil=0;s.wallStart=nil;guardMeter(p,s,100)
    p:SetAttribute("Guard","");p:SetAttribute("AttackDirection","");p:SetAttribute("Stance",false);p:SetAttribute("Weapon","Gun");p:SetAttribute("Ammo",s.ammo);p:SetAttribute("Gun",s.gun);p:SetAttribute("Power","Vector")
end
local function spawn(p,side,i)
    reset(p);p.Team=side;p.Neutral=false
    local ok, err = pcall(function() p:LoadCharacterAsync() end)
    if not ok then
        warn("Deadshift could not spawn " .. p.Name .. ": " .. tostring(err))
        return
    end
    local c=p.Character;if not c then return end
    local h=c:WaitForChild("Humanoid",5)
    local marker=arena.Spawns:FindFirstChild(side.Name..i)
    if c and marker then c:PivotTo(marker.CFrame*CFrame.new(0,3,0)) end
    if h then h.WalkSpeed=20;h.MaxHealth=100;h.Health=100 end
end
local function alive(t)
    local n=0;for p in pairs(participants) do if p.Parent and p.Team==t and body(p) then n+=1 end end;return n
end
local function roster()
    local a=Players:GetPlayers();table.sort(a,function(x,y)return x.UserId<y.UserId end);return a
end
local function rosterPresent(required)
    local count = 0
    for p in pairs(participants) do
        if p.Parent == Players then count += 1 end
    end
    return count == required
end

local function runMatch()
    if matchRunning then return end;matchRunning=true;scores={Blue=0,Red=0};participants={}
    local a=roster();local n=mode.PerTeam
    for i=1,n*2 do local p=a[i];if p then participants[p]=true;p.Team=i<=n and blue or red end end
    for _,p in ipairs(a) do if not participants[p] then p.Neutral=true end end
    while scores.Blue<mode.Wins and scores.Red<mode.Wins do
        if not rosterPresent(n * 2) then break end
        active=false;local bi,ri=0,0
        for _,p in ipairs(a) do if p.Parent and participants[p] then if p.Team==blue then bi+=1;spawn(p,blue,bi) else ri+=1;spawn(p,red,ri) end end end
        for i=3,1,-1 do status("Round starts in "..i);task.wait(1) end
        if not rosterPresent(n * 2) then break end
        active=true;local deadline=os.clock()+mode.RoundSeconds
        while alive(blue)>0 and alive(red)>0 and os.clock()<deadline do status("FIGHT  |  "..math.max(0,math.ceil(deadline-os.clock())).."s");task.wait(0.25) end
        active=false
        if not rosterPresent(n * 2) then break end
        local b,r=alive(blue),alive(red)
        if b>r then scores.Blue+=1;status("Blue wins round") elseif r>b then scores.Red+=1;status("Red wins round") else status("Draw — replay round") end
        task.wait(3)
    end
    status(scores.Blue>=mode.Wins and "BLUE WINS MATCH" or scores.Red>=mode.Wins and "RED WINS MATCH" or "Match ended")
    active=false;task.wait(5);matchRunning=false
end
remote.OnServerEvent:Connect(function(p,action,a,b)
    local s=state(p)
    if typeof(action) ~= "string" then return end
    local time = os.clock()
    if time - (s.inputWindow or 0) >= 1 then
        s.inputWindow = time
        s.inputCount = 0
    end
    s.inputCount = (s.inputCount or 0) + 1
    if s.inputCount > 45 then return end
    if action == "PowerSelect" and not active and a == "Vector" then
        p:SetAttribute("Power", a)
        return
    end
    if action=="GunSelect" and not active and Config.Gun[a] then s.gun=a;s.ammo=Config.Gun[a].Magazine;p:SetAttribute("Gun",a);p:SetAttribute("Ammo",s.ammo);return end
    if not ready(p) then return end
    local h,r,c=body(p);local now=os.clock()
    if action=="Guard" then
        if a=="None" then setGuard(p,s,nil);return end
        if s.strike or now < math.max(s.dashUntil, s.brokenUntil, s.recoveryUntil) then return end
        if a=="Left" or a=="Right" or a=="High" or a=="Low" then if s.guard~=a and cooldown(s,"GuardSwitch",0.15) then setGuard(p,s,a) end end;return
    end
    if action == "Feint" then
        if s.strike and now < s.strike.feintUntil and cooldown(s, "Feint", 1.2) then
            s.strike = nil
            s.recoveryUntil = now + 0.22
            s.cd.Melee = now + 0.26
            p:SetAttribute("AttackDirection", "")
        end
        return
    end
    if s.guard or s.strike or now < math.max(s.recoveryUntil, s.brokenUntil, s.dashUntil) then return end
    if action=="Equip" then if a=="Gun" or a=="Knife" then s.weapon=a;s.stance=false;p:SetAttribute("Weapon",a);p:SetAttribute("Stance",false) end;return end
    if action=="Stance" then s.stance=not s.stance;p:SetAttribute("Stance",s.stance);return end
    if action=="Reload" then
        local gun=Config.Gun[s.gun];if s.reload or s.ammo==gun.Magazine then return end;s.reload=true;local gunName=s.gun;local character=c
        task.delay(gun.Reload,function() if p.Parent and p.Character==character and s.gun==gunName then s.ammo=gun.Magazine;s.reload=false;p:SetAttribute("Ammo",s.ammo) end end);return
    end
    if not vector(a) then return end;local dir=a.Unit
    if action=="Dash" then
        if not cooldown(s,"Dash",Config.DashCooldown) then return end
        s.dashUntil=now+Config.DashDuration;s.weapon="Knife";s.stance=false;p:SetAttribute("Weapon","Knife");p:SetAttribute("Stance",false);p:SetAttribute("DashTime",workspace:GetServerTimeNow());local flat=Vector3.new(dir.X,0,dir.Z)
        if flat.Magnitude<0.01 then flat=r.CFrame.LookVector end
        r.AssemblyLinearVelocity=flat.Unit*Config.DashSpeed+Vector3.new(0,math.clamp(r.AssemblyLinearVelocity.Y,-16,16),0);return
    end
    if action=="Wall" then s.wallUntil=now+0.3;return end
    if action=="Shoot" and s.weapon=="Gun" and not s.stance then
        local gun=Config.Gun[s.gun];if s.reload or s.ammo<=0 or not cooldown(s,"Fire",gun.Delay) then return end
        s.ammo-=1;p:SetAttribute("Ammo",s.ammo)
        if s.gun=="Shotgun" then
            for i=1,8 do local spread=Vector3.new(math.random(-100,100),math.random(-100,100),math.random(-100,100))*0.00065;local v=target(p,dir+spread,gun.Range);if v then damage(p,v,gun.Damage,nil,nil) end end
        else local v=target(p,dir,gun.Range);if v then damage(p,v,gun.Damage,nil,nil) end end
        remote:FireAllClients("Shot",r.Position+Vector3.new(0,1.5,0),dir);return
    end
    if action=="Melee" and (s.stance or s.weapon=="Knife") then
        if not directions[b] then return end
        local knife = not s.stance
        local heavy = b == "High" or b == "Low"
        local startup = heavy and 0.36 or 0.24
        if not cooldown(s, "Melee", heavy and 0.65 or 0.48) then return end
        local amount = knife and (heavy and 24 or 17) or (heavy and 12 or 7)
        beginStrike(p, s, c, b, startup, true, function()
            local v = target(p, dir, knife and 6.5 or 6)
            if v then damage(p, v, amount, b) end
        end)
        return
    end
    if action == "Power" then
        local power = Config.Powers.Vector[b]
        if not power or not cooldown(s, b, power.Cooldown) then return end
        beginStrike(p, s, c, power.Guard, power.Startup, false, function()
            local v = target(p, dir, power.Range)
            if not v then return end
            local _, vr = body(v)
            if not vr then return end
            local offset = vr.Position - r.Position
            local flat = Vector3.new(offset.X, 0, offset.Z)
            local away = flat.Magnitude > 0.01 and flat.Unit or r.CFrame.LookVector
            local impulse
            if b == "Z" then
                impulse = away * 23 + Vector3.new(0, 39.84, 0)
            elseif b == "X" then
                if offset.Magnitude < 0.1 then return end
                impulse = -offset.Unit * 54 + Vector3.new(0, 12, 0)
            else
                impulse = away * 48 + Vector3.new(0, 10, 0)
            end
            damage(p, v, power.Damage, power.Guard, impulse)
            remote:FireAllClients("PowerFX", vr.Position, b)
        end)
    end
end)
Run.Heartbeat:Connect(function(dt)
    for p in pairs(participants) do
        local s=state(p);local h,r,c=body(p)
        local now = os.clock()
        if h and s.impulseUntil and s.impulseUntil > 0 and now >= s.impulseUntil then
            s.impulseUntil = 0
            if r:CanSetNetworkOwnership() then r:SetNetworkOwnershipAuto() end
        end
        if h and s.brokenUntil and s.brokenUntil > 0 and now >= s.brokenUntil then
            s.brokenUntil = 0
            guardMeter(p, s, 35)
        end
        if h and s.lastBlock and now - s.lastBlock >= 2 and s.guardMeter < 100 then
            guardMeter(p, s, s.guardMeter + 24 * dt)
        end
        if h and h.FloorMaterial ~= Enum.Material.Air then s.wallStart = nil end
        if active and h and not s.strike and now >= math.max(s.brokenUntil, s.impulseUntil) and (s.wallUntil or 0)>os.clock() and (s.dashUntil or 0)<os.clock() and not s.guard and h.FloorMaterial==Enum.Material.Air then
            local ray=params(c);local hit=workspace:Raycast(r.Position,r.CFrame.RightVector*3.5,ray) or workspace:Raycast(r.Position,-r.CFrame.RightVector*3.5,ray)
            if hit and hit.Instance:GetAttribute("WallRunnable") then local forward=r.CFrame.LookVector;local tangent=forward-hit.Normal*forward:Dot(hit.Normal);s.wallStart=s.wallStart or now;if now-s.wallStart<1.25 and tangent.Magnitude>0.1 then r.AssemblyLinearVelocity=tangent.Unit*29+Vector3.new(0,2,0) end end
        end
    end
end)
Players.PlayerRemoving:Connect(function(p) states[p]=nil;participants[p]=nil end)
status("Waiting for players")
local function train(p)
    participants = {[p] = true}
    spawn(p, blue, 1)
    local _, _, character = body(p)
    if not character then return end
    local archivable = character.Archivable
    character.Archivable = true
    local template = character:Clone()
    character.Archivable = archivable
    for _, child in template:GetDescendants() do
        if child:IsA("LuaSourceContainer") or child:IsA("Tool") then child:Destroy() end
    end
    local marker = arena.Spawns:FindFirstChild("Red1")
    active = true
    status("Training | Practice against the dummy")
    while p.Parent == Players do
        if not body(p) then spawn(p, blue, 1) end
        if not trainingDummy or not body(trainingDummy) then
            if trainingDummy then trainingDummy:Destroy() end
            trainingDummy = template:Clone()
            trainingDummy.Name = "Training Dummy"
            trainingDummy:PivotTo(marker.CFrame * CFrame.new(0, 3, 0))
            trainingDummy.Parent = arena
            local _, dummyRoot = body(trainingDummy)
            if dummyRoot and dummyRoot:CanSetNetworkOwnership() then dummyRoot:SetNetworkOwner(nil) end
        end
        task.wait(0.5)
    end
    active = false
    if trainingDummy then trainingDummy:Destroy(); trainingDummy = nil end
    template:Destroy()
end

if mode.Training then
    while true do
        status("Waiting for a trainee")
        local p = Players:GetPlayers()[1]
        if p then train(p) end
        task.wait(1)
    end
end

while true do if not matchRunning and #Players:GetPlayers()>=mode.PerTeam*2 then task.spawn(runMatch) else if not matchRunning then status("Waiting: "..#Players:GetPlayers().."/"..mode.PerTeam*2) end end;task.wait(1) end
]====]
local client=Instance.new("LocalScript");client.Name="CombatAlphaClient";client.Source=[====[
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
]====]
local objects = {root, maps, server, client, preview}
for i, object in ipairs(objects) do
    object:SetAttribute("DeadshiftManaged", true)
    local parent, name = table.unpack(slots[i])
    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end
    object.Parent = parent
end
print("Deadshift Combat Alpha 0.2 installed. Default mode: Duel.")
