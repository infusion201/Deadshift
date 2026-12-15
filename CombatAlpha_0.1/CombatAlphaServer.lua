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
local function status(msg) root:SetAttribute("Status",msg);root:SetAttribute("BlueScore",scores.Blue);root:SetAttribute("RedScore",scores.Red) end
local function state(p)
    if not states[p] then states[p]={gun="Rifle",weapon="Gun",guard=nil,cd={},ammo=24,stance=false} end
    return states[p]
end
local function body(p)
    local c=p.Character; if not c then return end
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
    if victim and victim.Team~=p.Team and participants[victim] then return victim end
end
local function damage(p,v,amount,direction,impulse)
    local vh,vr=body(v);local _,ar=body(p);if not vh or not ar then return false end
    local vs=state(v);local toAttacker=ar.Position-vr.Position
    if direction and vs.guard and toAttacker.Magnitude>0 and vr.CFrame.LookVector:Dot(toAttacker.Unit)>0.15 and vs.guard==direction then
        local perfect=os.clock()-(vs.guardTime or 0)<=0.15
        if not perfect then vh:TakeDamage(amount*0.2) end
        remote:FireClient(v,"Notice",perfect and "PERFECT BLOCK" or "BLOCKED")
        return false
    end
    vh:TakeDamage(amount)
    if impulse and vh.Health>0 and os.clock()>(vs.ccUntil or 0) then
        vs.ccUntil=os.clock()+1.1;vr.AssemblyLinearVelocity=impulse
    end
    return true
end
local function setGuard(p,s,d)
    s.guard=d;s.guardTime=os.clock();p:SetAttribute("Guard",d or "")
    local h=body(p);if h then h.WalkSpeed=d and 9 or 20 end
end
local function windup(p,d)
    p:SetAttribute("AttackDirection",d)
    task.delay(0.38,function() if p.Parent and p:GetAttribute("AttackDirection")==d then p:SetAttribute("AttackDirection","") end end)
end
local function reset(p)
    local s=state(p);s.cd={};p:SetAttribute("DashTime",0);s.guard=nil;s.guardTime=0;s.stance=false;s.weapon="Gun";s.ammo=Config.Gun[s.gun].Magazine;s.reload=false;s.ccUntil=0;s.wallUntil=0;s.dashUntil=0;s.attacking=false
    p:SetAttribute("Guard","");p:SetAttribute("AttackDirection","");p:SetAttribute("Stance",false);p:SetAttribute("Weapon","Gun");p:SetAttribute("Ammo",s.ammo);p:SetAttribute("Gun",s.gun);p:SetAttribute("Power","Vector")
end
local function spawn(p,side,i)
    reset(p);p.Team=side;p.Neutral=false;p:LoadCharacter()
    local c=p.Character or p.CharacterAdded:Wait();local h=c:WaitForChild("Humanoid",5)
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
local function runMatch()
    if matchRunning then return end;matchRunning=true;scores={Blue=0,Red=0};participants={}
    local a=roster();local n=mode.PerTeam
    for i=1,n*2 do local p=a[i];if p then participants[p]=true;p.Team=i<=n and blue or red end end
    for _,p in ipairs(a) do if not participants[p] then p.Neutral=true end end
    while scores.Blue<mode.Wins and scores.Red<mode.Wins do
        if #Players:GetPlayers()<n*2 then break end
        active=false;local bi,ri=0,0
        for _,p in ipairs(a) do if p.Parent and participants[p] then if p.Team==blue then bi+=1;spawn(p,blue,bi) else ri+=1;spawn(p,red,ri) end end end
        for i=3,1,-1 do status("Round starts in "..i);task.wait(1) end
        active=true;local deadline=os.clock()+mode.RoundSeconds
        while alive(blue)>0 and alive(red)>0 and os.clock()<deadline do status("FIGHT  |  "..math.max(0,math.ceil(deadline-os.clock())).."s");task.wait(0.25) end
        active=false;local b,r=alive(blue),alive(red)
        if b>r then scores.Blue+=1;status("Blue wins round") elseif r>b then scores.Red+=1;status("Red wins round") else status("Draw — replay round") end
        task.wait(3)
        local present=0;for p in pairs(participants) do if p.Parent then present+=1 end end;if present<n*2 then break end
    end
    status(scores.Blue>=mode.Wins and "BLUE WINS MATCH" or scores.Red>=mode.Wins and "RED WINS MATCH" or "Match ended")
    active=false;task.wait(5);matchRunning=false
end
remote.OnServerEvent:Connect(function(p,action,a,b)
    local s=state(p)
    if action=="GunSelect" and not active and Config.Gun[a] then s.gun=a;s.ammo=Config.Gun[a].Magazine;p:SetAttribute("Gun",a);p:SetAttribute("Ammo",s.ammo);return end
    if not ready(p) then return end
    local h,r,c=body(p);local now=os.clock()
    if action=="Guard" then
        if a=="None" then setGuard(p,s,nil);return end
        if s.attacking or now<(s.dashUntil or 0) then return end
        if a=="Left" or a=="Right" or a=="High" or a=="Low" then if s.guard~=a and cooldown(s,"GuardSwitch",0.15) then setGuard(p,s,a) end end;return
    end
    if action=="Equip" then if a=="Gun" or a=="Knife" then s.weapon=a;s.stance=false;p:SetAttribute("Weapon",a);p:SetAttribute("Stance",false) end;return end
    if action=="Stance" then s.stance=not s.stance;p:SetAttribute("Stance",s.stance);return end
    if s.guard or s.attacking then return end
    if action=="Reload" then
        local gun=Config.Gun[s.gun];if s.reload or s.ammo==gun.Magazine then return end;s.reload=true;local gunName=s.gun;local character=c
        task.delay(gun.Reload,function() if p.Parent and p.Character==character and s.gun==gunName then s.ammo=gun.Magazine;s.reload=false;p:SetAttribute("Ammo",s.ammo) end end);return
    end
    if not vector(a) then return end;local dir=a.Unit
    if action=="Dash" then
        if not cooldown(s,"Dash",Config.DashCooldown) then return end
        s.dashUntil=now+Config.DashDuration;s.weapon="Knife";s.stance=false;p:SetAttribute("Weapon","Knife");p:SetAttribute("Stance",false);p:SetAttribute("DashTime",workspace:GetServerTimeNow());r.AssemblyLinearVelocity=dir*Config.DashSpeed;return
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
        local dirs={Left=true,Right=true,High=true,Low=true};if not dirs[b] or not cooldown(s,"Melee",0.55) then return end
        local knife=not s.stance;local amount=knife and 22 or ((b=="High" or b=="Low") and 8 or 5)
        s.attacking=true;windup(p,b);local char=c
        task.delay(0.32,function()
            s.attacking=false;if not ready(p) or p.Character~=char then return end
            local v=target(p,dir,knife and 6.5 or 6);if v then damage(p,v,amount,b,nil) end
        end);return
    end
    if action=="Power" then
        local key=b;local cds={Z=8,X=12,V=18};if not cds[key] or not cooldown(s,key,cds[key]) then return end
        local v=target(p,dir,key=="X" and 32 or 18);if not v then return end
        local _,vr=body(v);if not vr then return end
        local horizontal=Vector3.new(dir.X,0,dir.Z);if horizontal.Magnitude<0.01 then horizontal=r.CFrame.LookVector end;horizontal=horizontal.Unit
        if key=="Z" then damage(p,v,8,"High",horizontal*23+Vector3.new(0,39.84,0))
        elseif key=="X" then local pull=r.Position-vr.Position;if pull.Magnitude>0.1 then damage(p,v,0,"High",pull.Unit*40) end
        else damage(p,v,10,"Right",horizontal*48+Vector3.new(0,10,0)) end
        remote:FireAllClients("PowerFX",vr.Position,key)
    end
end)
Run.Heartbeat:Connect(function()
    if not active then return end
    for p in pairs(participants) do
        local s=state(p);local h,r,c=body(p)
        if h and (s.wallUntil or 0)>os.clock() and (s.dashUntil or 0)<os.clock() and not s.guard and h.FloorMaterial==Enum.Material.Air then
            local ray=params(c);local hit=workspace:Raycast(r.Position,r.CFrame.RightVector*3.5,ray) or workspace:Raycast(r.Position,-r.CFrame.RightVector*3.5,ray)
            if hit and hit.Instance:GetAttribute("WallRunnable") then local forward=r.CFrame.LookVector;local tangent=forward-hit.Normal*forward:Dot(hit.Normal);if tangent.Magnitude>0.1 then r.AssemblyLinearVelocity=tangent.Unit*29+Vector3.new(0,2,0) end end
        end
    end
end)
Players.PlayerRemoving:Connect(function(p) states[p]=nil;participants[p]=nil end)
status("Waiting for players")
while true do if not matchRunning and #Players:GetPlayers()>=mode.PerTeam*2 then task.spawn(runMatch) else if not matchRunning then status("Waiting: "..#Players:GetPlayers().."/"..mode.PerTeam*2) end end;task.wait(1) end
