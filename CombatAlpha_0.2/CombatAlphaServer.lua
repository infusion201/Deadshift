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
