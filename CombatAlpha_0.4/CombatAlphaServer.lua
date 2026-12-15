local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Teams = game:GetService("Teams")
local Run = game:GetService("RunService")
local root = RS:WaitForChild("CombatAlpha")
local Config = require(root.Config)
local remote = root.Action
local A = require(root.Arsenal)
local Moves = require(root.Moves)
local Models = require(root.Models)
local Powers = require(root.Powers)
local profiles = require(root.Profiles).new()
local Movement = require(root.Movement)
local powerRuntime
local mode = assert(Config.Modes[Config.Mode], "Invalid combat mode")
local maps = SS:WaitForChild("CombatAlphaMaps")
local preview = workspace:FindFirstChild("CombatAlphaPreview")
if preview and preview:GetAttribute("DeadshiftManaged") then
	preview:Destroy()
end
local old = workspace:FindFirstChild("ActiveCombatArena")
if old and old:GetAttribute("DeadshiftManaged") then
	old:Destroy()
end
local arena = maps[mode.Map]:Clone()
arena:SetAttribute("DeadshiftManaged", true)
arena.Name = "ActiveCombatArena"
arena.Parent = workspace
local function team(name, color)
	local t = Teams:FindFirstChild(name) or Instance.new("Team")
	t.Name = name
	t.TeamColor = BrickColor.new(color)
	t.AutoAssignable = false
	t.Parent = Teams
	return t
end
local blue = team("Blue", "Bright blue")
local red = team("Red", "Bright red")
Players.CharacterAutoLoads = false
local states = {}
local participants = {}
local active = false
local matchRunning = false
local scores = { Blue = 0, Red = 0 }
local trainingDummy
local function status(msg)
	root:SetAttribute("RoundActive", active)
	root:SetAttribute("Status", msg)
	root:SetAttribute("BlueScore", scores.Blue)
	root:SetAttribute("RedScore", scores.Red)
end
local function state(p)
	if not states[p] then
		states[p] =
			{ power = "Vector", gun = "Raptor", parts = {}, builds = {}, cd = {}, stats = A.calculate("Raptor", {}) }
	end
	return states[p]
end
local function body(p)
	local c = p:IsA("Model") and p or p.Character
	if not c then
		return
	end
	local h = c:FindFirstChildOfClass("Humanoid")
	local r = c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then
		return h, r, c
	end
	return nil
end
local function ready(p)
	return active and participants[p] and body(p) ~= nil
end
local function cooldown(s, key, seconds)
	local n = os.clock()
	if (s.cd[key] or 0) > n then
		return false
	end
	s.cd[key] = n + seconds
	return true
end
local function vector(v)
	return typeof(v) == "Vector3"
		and v.Magnitude > 0.001
		and v.Magnitude < 100000
		and v.X == v.X
		and v.Y == v.Y
		and v.Z == v.Z
end
local function params(c)
	local r = RaycastParams.new()
	r.FilterType = Enum.RaycastFilterType.Exclude
	r.FilterDescendantsInstances = { c }
	return r
end
local function target(p, dir, range)
	local h, r, c = body(p)
	if not h then
		return
	end
	local hit = workspace:Raycast(r.Position + Vector3.new(0, 1.5, 0), dir.Unit * range, params(c))
	if not hit then
		return
	end
	local model = hit.Instance:FindFirstAncestorOfClass("Model")
	local victim = model and Players:GetPlayerFromCharacter(model)
	if model and model == trainingDummy then
		return model, hit
	end
	if victim and victim.Team ~= p.Team and participants[victim] then
		return victim, hit
	end
	return nil
end
local function setGuard(p, s, direction)
	s.guard = direction
	s.guardTime = os.clock()
	p:SetAttribute("Guard", direction or "")
end

local function guardMeter(p, s, value)
	s.guardMeter = math.clamp(value, 0, 100)
	p:SetAttribute("GuardStamina", math.floor(s.guardMeter))
end

local function damage(p, v, amount, direction, impulse)
	local vh, vr = body(v)
	local _, ar = body(p)
	if not vh or not ar then
		return
	end
	local attackerState = state(p)
	local time = os.clock()
	if direction and amount > 0 then
		if attackerState.lastVictim ~= v or time - attackerState.lastHit > 1.2 then
			attackerState.chain = 0
		end
		amount *= Moves.scale(attackerState.chain)
	end
	local function landed()
		if direction and amount > 0 then
			attackerState.lastVictim = v
			attackerState.lastHit = time
			attackerState.chain += 1
		end
		if mode.Training and p ~= trainingDummy then
			remote:FireClient(p, "Notice", string.format("%.1f damage", amount))
		end
	end
	if v == trainingDummy then
		landed()
		if amount > 0 then
			vh:TakeDamage(amount)
		end
		if impulse and vh.Health > 0 then
			vr.AssemblyLinearVelocity = impulse
		end
		return true
	end
	local vs = state(v)
	local now = os.clock()
	if not direction and now < (vs.deflectUntil or 0) then
		local delta = ar.Position - vr.Position
		if delta.Magnitude > 0.01 and vr.CFrame.LookVector:Dot(delta.Unit) > 0.65 then
			return false
		end
	end
	local toAttacker = ar.Position - vr.Position
	local reduction = Moves.block(vs.guard, direction, vr.CFrame.LookVector:Dot(toAttacker.Unit), now - vs.guardTime)
	if reduction < 1 then
		local perfect = reduction == 0
		vs.lastBlock = now
		guardMeter(v, vs, vs.guardMeter - (perfect and 8 or 14 + amount))
		if perfect then
			state(p).recoveryUntil = now + 0.45
		end
		if not perfect then
			vh:TakeDamage(amount * reduction)
		end
		if vs.guardMeter == 0 then
			setGuard(v, vs, nil)
			vs.brokenUntil = now + 0.8
			-- Restore enough stamina after the break to defend again.
			remote:FireClient(v, "Notice", "GUARD BROKEN")
		elseif perfect then
			remote:FireClient(v, "Notice", "PERFECT BLOCK")
		else
			remote:FireClient(v, "Notice", "BLOCKED")
		end
		return
	end
	landed()
	if amount > 0 then
		vh:TakeDamage(amount)
	end
	if impulse and vh.Health > 0 and now > vs.ccUntil then
		vs.ccUntil = now + 0.65
		vs.impulseUntil = now + 0.35
		if vr:CanSetNetworkOwnership() then
			vr:SetNetworkOwner(nil)
		end
		vr.AssemblyLinearVelocity = impulse
	end
	return true
end

local function beginStrike(p, s, character, direction, startup, feintable, resolve)
	local strike = { feintUntil = feintable and os.clock() + startup * 0.55 or 0 }
	s.strike = strike
	p:SetAttribute("AttackDirection", direction)
	task.delay(startup, function()
		if s.strike ~= strike then
			return
		end
		s.strike = nil
		if p.Character ~= character or not ready(p) then
			return
		end
		p:SetAttribute("AttackDirection", "")
		resolve()
	end)
end

local function publish(p, s)
	p:SetAttribute("Ammo", s.ammo)
	p:SetAttribute("Reserve", s.reserve)
	p:SetAttribute("Gun", s.gun)
	p:SetAttribute("Zoom", s.stats.Zoom)
	p:SetAttribute("Ready", s.stats.Ready)
	p:SetAttribute("ADS", s.stats.ADS)
	p:SetAttribute("Weapon", s.weapon)
	p:SetAttribute("Stance", s.stance)
	Models.equip(p.Character, s.stance and "Hands" or s.weapon, s.stats, s.parts)
end
local function stop(p, s, now)
	if s.sprint then
		s.readyAt = now + s.stats.Ready
		p:SetAttribute("FireAt", workspace:GetServerTimeNow() + s.stats.Ready)
	end
	s.sprint = false
	s.aim = nil
	p:SetAttribute("Aiming", false)
	p:SetAttribute("Sprint", false)
end
local function reset(p)
	local s = state(p)
	s.weapon = "Knife"
	s.stance = false
	s.ammo = s.stats.Magazine
	s.reserve = s.stats.Reserve
	s.guard = nil
	s.guardTime = 0
	s.strike = nil
	s.lastVictim = nil
	s.bloom = 0
	s.anchor = nil
	s.pending = nil
	s.wallStart = nil
	s.wallNormal = nil
	s.jumped = false
	s.lastBlock = 0
	s.ccUntil = 0
	s.wallUntil = 0
	s.dashUntil = 0
	s.slide = nil
	s.carryUntil = 0
	p:SetAttribute("Sliding", false)
	s.brokenUntil = 0
	s.recoveryUntil = 0
	s.impulseUntil = 0
	stop(p, s, os.clock())
	s.readyAt = 0
	guardMeter(p, s, 100)
	p:SetAttribute("Guard", "")
	p:SetAttribute("AttackDirection", "")
	p:SetAttribute("Action", "")
	p:SetAttribute("Power", s.power)
	s.history = {}
	s.energy = 0
	s.charge = nil
	s.deflectUntil = 0
end
local function spawn(p, side, i)
	reset(p)
	p.Team = side
	p.Neutral = false
	local ok, err = pcall(function()
		p:LoadCharacterAsync()
	end)
	if not ok then
		warn("Deadshift could not spawn " .. p.Name .. ": " .. tostring(err))
		return
	end
	local c = p.Character
	if not c then
		return
	end
	local h = c:WaitForChild("Humanoid", 5)
	local marker = arena.Spawns:FindFirstChild(side.Name .. i)
	if c and marker then
		c:PivotTo(marker.CFrame * CFrame.new(0, 3, 0))
	end
	publish(p, state(p))
	if h then
		local shield = c:FindFirstChildOfClass("ForceField")
		if shield then
			shield:Destroy()
		end
		h.WalkSpeed = 0
		h.MaxHealth = 100
		h.Health = 100
	end
end
local function alive(t)
	local n = 0
	for p in pairs(participants) do
		if p.Parent and p.Team == t and body(p) then
			n += 1
		end
	end
	return n
end
local function roster()
	local a = {}
	for _, player in Players:GetPlayers() do
		if not player:GetAttribute("AwaitRematch") then
			table.insert(a, player)
		end
	end
	table.sort(a, function(x, y)
		return x.UserId < y.UserId
	end)
	return a
end
local function rosterPresent(required)
	local count = 0
	for p in pairs(participants) do
		if p.Parent == Players then
			count += 1
		end
	end
	return count == required
end

local function selectionRoster()
	local list = {}
	for p in participants do
		table.insert(list, { Player = p, Team = p.Team, Power = state(p).power })
	end
	return list
end
local function selectPower(p, id)
	local list = selectionRoster()
	local record
	for _, entry in list do
		if entry.Player == p then
			record = entry
		end
	end
	if not record then
		return false
	end
	if not Powers.choose(list, record, id, true) then
		return false
	end
	state(p).power = id
	p:SetAttribute("Power", id)
	state(p).locked = false
	p:SetAttribute("Locked", false)
	return true
end
powerRuntime = require(root.PowerRuntime)({
	body = body,
	state = state,
	params = params,
	ready = ready,
	damage = damage,
	target = target,
	remote = remote,
	bodyCharacter = function(p)
		local _, _, c = body(p)
		return c
	end,
	enemies = function(p)
		local list = {}
		for other in participants do
			if other.Team ~= p.Team then
				table.insert(list, other)
			end
		end
		if trainingDummy then
			table.insert(list, trainingDummy)
		end
		return list
	end,
})
local function runMatch()
	if matchRunning then
		return
	end
	matchRunning = true
	scores = { Blue = 0, Red = 0 }
	participants = {}
	local a = roster()
	local n = mode.PerTeam
	for i = 1, n * 2 do
		local p = a[i]
		if p then
			participants[p] = true
			p.Team = i <= n and blue or red
			state(p).power = Powers.Order[(i - 1) % n + 1]
		end
	end
	for _, p in ipairs(a) do
		if not participants[p] then
			p.Neutral = true
		end
	end
	while scores.Blue < mode.Wins and scores.Red < mode.Wins do
		if not rosterPresent(n * 2) then
			break
		end
		active = false
		local bi, ri = 0, 0
		for _, p in ipairs(a) do
			if p.Parent and participants[p] then
				if p.Team == blue then
					bi += 1
					spawn(p, blue, bi)
				else
					ri += 1
					spawn(p, red, ri)
				end
			end
		end
		for p in participants do
			state(p).locked = false
			p:SetAttribute("Locked", false)
		end
		for i = 20, 1, -1 do
			status("Round starts in " .. i)
			task.wait(1)
		end
		if not rosterPresent(n * 2) then
			break
		end
		for p in participants do
			state(p).locked = true
			p:SetAttribute("Locked", true)
		end
		active = true
		local deadline = os.clock() + mode.RoundSeconds
		while alive(blue) > 0 and alive(red) > 0 and os.clock() < deadline do
			status("FIGHT  |  " .. math.max(0, math.ceil(deadline - os.clock())) .. "s")
			task.wait(0.25)
		end
		active = false
		if not rosterPresent(n * 2) then
			break
		end
		local b, r = alive(blue), alive(red)
		if b > r then
			scores.Blue += 1
			status("Blue wins round")
		elseif r > b then
			scores.Red += 1
			status("Red wins round")
		else
			status("Draw — replay round")
		end
		task.wait(3)
	end
	status(
		scores.Blue >= mode.Wins and "BLUE WINS MATCH" or scores.Red >= mode.Wins and "RED WINS MATCH" or "Match ended"
	)
	active = false
	for player in participants do
		player:SetAttribute("AwaitRematch", true)
		if player.Character then
			player.Character:Destroy()
		end
	end
	participants = {}
	task.wait(5)
	matchRunning = false
end
remote.OnServerEvent:Connect(function(p, action, a, b)
	local s = state(p)
	if typeof(action) ~= "string" then
		return
	end
	local time = os.clock()
	if time - (s.inputWindow or 0) >= 1 then
		s.inputWindow = time
		s.inputCount = 0
	end
	s.inputCount = (s.inputCount or 0) + 1
	if s.inputCount > 45 then
		return
	end
	if mode.Training and action == "Drill" and ready(p) and cooldown(s, "Drill", 0.4) then
		s.drill = ((s.drill or 0) + 1) % 3
		p:SetAttribute("Drill", ({ "Stand", "Move", "Guard" })[s.drill + 1])
		return
	end
	if action == "Rematch" and p:GetAttribute("AwaitRematch") then
		p:SetAttribute("AwaitRematch", false)
		return
	end
	if action == "LoadPresets" and not s.loading and cooldown(s, "LoadPresets", 5) then
		s.loading = true
		local profile = profiles:load(p.UserId)
		s.loading = false
		if not p.Parent then
			return
		end
		p:SetAttribute("Storage", profile and "Available" or "Unavailable")
		if profile then
			s.builds = profile.builds
			remote:FireClient(p, "Presets", profile.builds)
		end
		return
	end
	if action == "PowerSelect" and (not active or mode.Training) then
		if mode.Training and (s.strike or s.pending or time < s.recoveryUntil or time < s.dashUntil) then
			return
		end
		if selectPower(p, a) then
			s.charge = nil
			s.echo = nil
			s.energy = 0
			s.history = {}
			s.deflectUntil = 0
			for key in Powers.Cooldowns do
				p:SetAttribute(
					key .. "Until",
					workspace:GetServerTimeNow() + math.max(0, (s.cd[s.power .. key] or 0) - time)
				)
			end
		end
		return
	end
	if action == "LockPower" and (not active or mode.Training) and participants[p] then
		s.locked = true
		p:SetAttribute("Locked", true)
		return
	end
	if action == "Build" and (not active or mode.Training) then
		if not s.locked or s.loading then
			return
		end
		if type(a) ~= "string" or type(b) ~= "table" or not cooldown(s, "Build", 0.25) then
			return
		end
		local g = A.calculate(a, b.parts)
		if not g or type(b.slot) ~= "number" or b.slot % 1 ~= 0 or b.slot < 1 or b.slot > 5 then
			return
		end
		if type(b.name) ~= "string" or #b.name > 24 or not b.name:match("^[%w _%-]+$") then
			return
		end
		if active and (s.pending or s.strike or s.guard or not ready(p)) then
			return
		end
		s.builds[a] = s.builds[a] or {}
		local build = { parts = b.parts, name = b.name, slot = b.slot }
		s.builds[a][b.slot] = build
		s.gun, s.parts, s.stats = a, b.parts, g
		s.shots, s.hits = 0, 0
		p:SetAttribute("Accuracy", 0)
		s.ammo, s.reserve = g.Magazine, g.Reserve
		s.weapon, s.stance = "Knife", false
		stop(p, s, time)
		publish(p, s)
		remote:FireClient(p, "Saved", a, build)
		profiles:saveSlot(p.UserId, a, build, function(ok)
			if p.Parent then
				p:SetAttribute("Storage", ok and "Saved" or "Save unavailable")
			end
		end)
		return
	end
	if not ready(p) then
		return
	end
	local h, r, c = body(p)
	local now = os.clock()
	local g = s.stats
	if action == "Guard" and a == "None" then
		setGuard(p, s, nil)
		return
	end
	if action == "ADS" and a == false then
		s.aim = nil
		p:SetAttribute("Aiming", false)
		return
	end
	if action == "Sprint" and a == false then
		if s.sprint then
			stop(p, s, now)
		end
		return
	end
	if s.pending then
		return
	end
	if action == "Guard" then
		if s.slide or s.strike or now < math.max(s.dashUntil, s.brokenUntil, s.recoveryUntil) then
			return
		end
		if a == "Left" or a == "Right" or a == "High" or a == "Low" then
			if s.guard ~= a then
				local canPerfect = cooldown(s, "GuardSwitch", 0.25)
				stop(p, s, now)
				setGuard(p, s, a)
				if not canPerfect then
					s.guardTime = now - 1
				end
			end
		end
		return
	end
	if action == "Feint" then
		if s.strike and now < s.strike.feintUntil and cooldown(s, "Feint", 1.2) then
			s.strike = nil
			s.recoveryUntil = now + 0.22
			p:SetAttribute("Action", "")
			p:SetAttribute("AttackDirection", "")
		end
		return
	end
	if s.guard or s.strike or now < math.max(s.recoveryUntil, s.brokenUntil, s.dashUntil) then
		return
	end
	if s.slide then
		if action == "SlideJump" and now - s.slide.start < Movement.Duration then
			local speed = Movement.jumpCarry(s.slide.sprint, Movement.slideSpeed(s.slide.sprint, now - s.slide.start))
			r.AssemblyLinearVelocity = s.slide.direction * speed + Vector3.yAxis * math.min(h.JumpPower, 50)
			h:ChangeState(Enum.HumanoidStateType.Jumping)
			s.carryUntil = now + Movement.CarryTime
			s.carrySpeed = speed
			s.slide = nil
			p:SetAttribute("Sliding", false)
		end
		return
	end
	if action == "Slide" then
		local gear = s.weapon == "Gun" and not s.stance and g or A.Knife
		local horizontal = r.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		if
			not Movement.canSlide(s.sprint, h.FloorMaterial ~= Enum.Material.Air, horizontal.Magnitude, gear.Sprint)
			or not cooldown(s, "Slide", Movement.Cooldown)
		then
			return
		end
		stop(p, s, now)
		s.slide = { start = now, direction = horizontal.Unit, sprint = gear.Sprint }
		r.AssemblyLinearVelocity = horizontal.Unit * Movement.slideSpeed(gear.Sprint, 0)
			+ Vector3.yAxis * r.AssemblyLinearVelocity.Y
		p:SetAttribute("Sliding", true)
		return
	end
	if action == "Sprint" and a == true then
		if not s.aim then
			s.sprint = true
			p:SetAttribute("Sprint", true)
		end
		return
	end
	if action == "ADS" and a == true and s.weapon == "Gun" and not s.stance then
		stop(p, s, now)
		s.aim = now + g.ADS
		p:SetAttribute("Aiming", true)
		return
	end
	local function transition(kind, duration, finish)
		stop(p, s, now)
		local token = {}
		s.pending = token
		p:SetAttribute("Action", kind)
		task.delay(duration, function()
			if s.pending ~= token or p.Character ~= c then
				return
			end
			s.pending = nil
			p:SetAttribute("Action", "")
			if ready(p) then
				finish()
				publish(p, s)
			end
		end)
	end
	if action == "Equip" or action == "Stance" then
		local stance = action == "Stance" and not s.stance
		local dest = action == "Stance" and s.weapon or a
		if dest ~= "Gun" and dest ~= "Knife" then
			return
		end
		if dest == s.weapon and stance == s.stance then
			return
		end
		local old = s.weapon == "Gun" and not s.stance and g or A.Knife
		local new = dest == "Gun" and not stance and g or A.Knife
		transition("Equip", old.Holster + new.Equip, function()
			s.weapon, s.stance = dest, stance
		end)
		return
	end
	if action == "Inspect" and cooldown(s, "Inspect", 1.5) then
		transition("Inspect", 0.85, function() end)
		return
	end
	if action == "Reload" then
		if s.weapon ~= "Gun" or s.stance or s.ammo >= g.Magazine or s.reserve <= 0 then
			return
		end
		transition("Reload", s.ammo == 0 and g.Empty or g.Reload, function()
			local transfer = math.min(g.Magazine - s.ammo, s.reserve)
			s.ammo += transfer
			s.reserve -= transfer
		end)
		return
	end
	if not vector(a) then
		return
	end
	local dir = a.Unit
	if action == "Dash" then
		if not cooldown(s, "Dash", Config.DashCooldown) then
			return
		end
		stop(p, s, now)
		s.dashUntil = now + Config.DashDuration
		s.weapon = "Knife"
		s.stance = false
		p:SetAttribute("Weapon", "Knife")
		p:SetAttribute("Stance", false)
		p:SetAttribute("DashTime", workspace:GetServerTimeNow())
		local flat = Vector3.new(dir.X, 0, dir.Z)
		publish(p, s)
		if flat.Magnitude < 0.01 then
			flat = r.CFrame.LookVector
		end
		if r:CanSetNetworkOwnership() then
			r:SetNetworkOwner(nil)
			s.impulseUntil = now + Config.DashDuration
		end
		r.AssemblyLinearVelocity = flat.Unit * Config.DashSpeed
			+ Vector3.new(0, math.clamp(r.AssemblyLinearVelocity.Y, -16, 16), 0)
		return
	end
	if action == "WallJump" and s.wallNormal and now - s.lastWall < 0.16 and not s.jumped then
		s.jumped = true
		s.wallUntil = 0
		r.AssemblyLinearVelocity = s.wallNormal * 26 + Vector3.yAxis * 32
		return
	end
	if action == "Wall" then
		s.wallUntil = now + 0.3
		return
	end
	if action == "Shoot" and s.weapon == "Gun" and not s.stance then
		if s.sprint then
			stop(p, s, now)
		end
		if now < s.readyAt or s.ammo <= 0 or now < (s.cd.Fire or 0) - (g.Auto and 0.012 or 0) then
			return
		end
		s.cd.Fire = math.max(now - (g.Auto and 0.012 or 0), s.cd.Fire or 0) + 60 / g.RPM
		s.ammo -= 1
		p:SetAttribute("Ammo", s.ammo)
		local spread = s.aim and now >= s.aim and g.Aim or g.Hip
		local frame = CFrame.lookAt(Vector3.zero, dir)
		local bloom = math.max(0, (s.bloom or 0) - (now - (s.lastShot or 0)) / g.Recovery * 4)
		s.bloom = math.min(4, bloom + 1)
		s.lastShot = now
		local connected = false
		for i = 1, g.Pellets or 1 do
			local yaw = (math.random() - 0.5) * (spread * 2 + bloom * g.Horizontal)
			local pitch = (math.random() - 0.5) * spread * 2 + bloom * g.Vertical * 0.18
			local ray = (frame * CFrame.Angles(math.rad(pitch), math.rad(yaw), 0)).LookVector
			local v, hit = target(p, ray, math.max(85, g.Range * 2))
			if v then
				connected = damage(p, v, A.hit(g, hit.Distance, hit.Instance.Name)) or connected
			end
		end
		if mode.Training then
			s.shots = (s.shots or 0) + 1
			s.hits = (s.hits or 0) + (connected and 1 or 0)
			p:SetAttribute("Accuracy", math.round(s.hits * 100 / s.shots))
		end
		remote:FireClient(p, "Kick", g.Vertical, g.Horizontal)
		if connected then
			remote:FireClient(p, "HitConfirm")
		end
		remote:FireAllClients("Shot", r.Position + Vector3.new(0, 1.5, 0), dir)
		return
	end
	if action == "Melee" and (s.stance or s.weapon == "Knife") and type(b) == "table" then
		local id = Moves.select(not s.stance, b.axis, b.secondary == true, h.FloorMaterial == Enum.Material.Air)
		local m = s.stance and Powers.move(s.power, Moves.List[id], s.lastMove, id, now - (s.moveAt or 0))
			or Moves.List[id]
		if not cooldown(s, "Melee", m.Startup + m.Window + m.Recovery) then
			return
		end
		stop(p, s, now)
		p:SetAttribute("Action", id)
		p:SetAttribute("MotionStart", workspace:GetServerTimeNow())
		s.lastMove = id
		s.moveAt = now
		beginStrike(p, s, c, m.Side, m.Startup, true, function()
			s.recoveryUntil = os.clock() + m.Window + m.Recovery
			p:SetAttribute("Action", "")
			local deadline = os.clock() + m.Window
			repeat
				if p.Character ~= c or not ready(p) then
					return
				end
				local v = target(p, dir, m.Range)
				if v then
					local landed =
						damage(p, v, m.Damage, m.Side, dir * m.Push + Vector3.yAxis * (id == "Uppercut" and 24 or 3))
					if landed and s.stance then
						local _, vr = body(v)
						if vr then
							s.echo = { pos = vr.Position, time = os.clock() }
						end
						if s.energyMove ~= id and now - (s.energyAt or 0) >= 0.45 then
							s.energy = math.min(4, (s.energy or 0) + 1)
							s.energyMove = id
							s.energyAt = now
						end
					end
					remote:FireAllClients("Impact", r.Position + dir * 4, m.Side)
					break
				end
				Run.Heartbeat:Wait()
			until os.clock() > deadline
		end)
		return
	end
	if action == "Power" then
		local definition = Powers.Definitions[s.power]
		local ability = definition and definition[b]
		if not ability then
			return
		end
		local detonate = ability.Kind == "Charge" and s.charge and s.charge.expires > now
		if not detonate and not cooldown(s, s.power .. b, Powers.Cooldowns[b]) then
			return
		end
		stop(p, s, now)
		p:SetAttribute(b .. "Until", workspace:GetServerTimeNow() + math.max(0, (s.cd[s.power .. b] or 0) - now))
		beginStrike(p, s, c, ability.Guard, ability.Startup, false, function()
			s.recoveryUntil = os.clock() + 0.22
			powerRuntime.cast(p, b, dir, ability)
		end)
	end
end)
Run.Heartbeat:Connect(function(dt)
	for p in pairs(participants) do
		local s = state(p)
		local h, r, c = body(p)
		local now = os.clock()
		if h then
			s.history = s.history or {}
			table.insert(s.history, { time = now, pos = r.Position })
			while #s.history > 1 and now - s.history[2].time >= 2 do
				table.remove(s.history, 1)
			end
			if now - (s.energyAt or 0) > 3 then
				s.energy = math.max(0, (s.energy or 0) - dt)
			end
			p:SetAttribute("Energy", math.floor(s.energy or 0))
		end
		if h and s.impulseUntil and s.impulseUntil > 0 and now >= s.impulseUntil then
			s.impulseUntil = 0
			if r:CanSetNetworkOwnership() then
				r:SetNetworkOwnershipAuto()
			end
		end
		if h and s.brokenUntil and s.brokenUntil > 0 and now >= s.brokenUntil then
			s.brokenUntil = 0
			guardMeter(p, s, 35)
		end
		if h and s.lastBlock and now - s.lastBlock >= 2 and s.guardMeter < 100 then
			guardMeter(p, s, s.guardMeter + 24 * dt)
		end
		if h and h.FloorMaterial ~= Enum.Material.Air then
			s.wallStart = nil
			s.jumped = false
			s.wallNormal = nil
		end
		local gear = s.weapon == "Gun" and not s.stance and s.stats or A.Knife
		if h then
			h.WalkSpeed = not active and 0 or s.guard and 9 or A.speed(gear, s.sprint, s.aim)
			local slideSpeed = 0
			if s.slide then
				local elapsed = now - s.slide.start
				local slide = s.slide
				if
					not active
					or elapsed >= Movement.Duration
					or now < s.impulseUntil
					or h.FloorMaterial == Enum.Material.Air
					or workspace:Raycast(r.Position, slide.direction * 2.1, params(c))
				then
					s.slide = nil
					p:SetAttribute("Sliding", false)
				else
					slideSpeed = Movement.slideSpeed(slide.sprint, elapsed)
					r.AssemblyLinearVelocity = slide.direction * slideSpeed + Vector3.yAxis * r.AssemblyLinearVelocity.Y
				end
			end
			-- Budget horizontal distance over time, allowing packet bursts and server impulses.
			if not active or not s.anchor or now < s.impulseUntil or now < s.dashUntil then
				s.anchor = r.CFrame
				s.distanceBudget = 12
			elseif r.Position and s.anchor.Position then
				local delta = (r.Position - s.anchor.Position) * Vector3.new(1, 0, 1)
				local allowed = math.max(
					h.WalkSpeed,
					slideSpeed,
					now < (s.carryUntil or 0) and s.carrySpeed or 0,
					s.wallNormal and now - s.lastWall < 0.35 and 32 or 0
				)
				s.distanceBudget = math.min(14, s.distanceBudget + allowed * dt * 1.18)
				if delta.Magnitude > s.distanceBudget then
					r.CFrame = s.anchor
					r.AssemblyLinearVelocity = Vector3.zero
				else
					s.distanceBudget -= delta.Magnitude
					s.anchor = r.CFrame
				end
			end
		end
		if
			active
			and h
			and not s.pending
			and not s.strike
			and now >= math.max(s.brokenUntil, s.impulseUntil)
			and (s.wallUntil or 0) > os.clock()
			and (s.dashUntil or 0) < os.clock()
			and not s.guard
			and h.FloorMaterial == Enum.Material.Air
		then
			local ray = params(c)
			local hit = workspace:Raycast(r.Position, r.CFrame.RightVector * 3.5, ray)
				or workspace:Raycast(r.Position, -r.CFrame.RightVector * 3.5, ray)
			if hit and hit.Instance:GetAttribute("WallRunnable") then
				local forward = r.CFrame.LookVector
				local tangent = forward - hit.Normal * forward:Dot(hit.Normal)
				s.wallStart = s.wallStart or now
				if not s.jumped and now - s.wallStart < 1.25 and tangent.Magnitude > 0.1 then
					s.wallNormal = hit.Normal
					s.lastWall = now
					r.AssemblyLinearVelocity = tangent.Unit * (30 - gear.Weight * 0.7) + Vector3.new(0, 2, 0)
				end
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p)
	states[p] = nil
	participants[p] = nil
end)
status("Waiting for players")
local function train(p)
	participants = { [p] = true }
	spawn(p, blue, 1)
	local _, _, character = body(p)
	if not character then
		return
	end
	local archivable = character.Archivable
	character.Archivable = true
	local template = character:Clone()
	character.Archivable = archivable
	for _, child in template:GetDescendants() do
		if
			child:IsA("ForceField")
			or child.Name == "DeadshiftGear"
			or child:IsA("LuaSourceContainer")
			or child:IsA("Tool")
		then
			child:Destroy()
		end
	end
	local marker = arena.Spawns:FindFirstChild("Red1")
	active = true
	status("Training | Practice against the dummy")
	local nextHit = 0
	local cycle = 0
	while p.Parent == Players do
		if not body(p) then
			spawn(p, blue, 1)
		end
		if not trainingDummy or not body(trainingDummy) then
			if trainingDummy then
				states[trainingDummy] = nil
				trainingDummy:Destroy()
			end
			trainingDummy = template:Clone()
			trainingDummy.Name = "Training Dummy"
			trainingDummy:PivotTo(marker.CFrame * CFrame.new(0, 3, 0))
			trainingDummy.Parent = arena
			local _, dummyRoot = body(trainingDummy)
			if dummyRoot and dummyRoot:CanSetNetworkOwnership() then
				dummyRoot:SetNetworkOwner(nil)
			end
		end
		local s = state(p)
		local dummy, origin = body(trainingDummy)
		local _, targetRoot = body(p)
		if dummy and s.drill == 1 then
			dummy:MoveTo(marker.Position + Vector3.xAxis * math.sin(os.clock() * 1.3) * 13)
		elseif dummy and s.drill == 2 and targetRoot and os.clock() >= nextHit then
			local delta = targetRoot.Position - origin.Position
			if delta.Magnitude < 8 then
				cycle = cycle % 4 + 1
				local side = ({ "Left", "High", "Right", "Low" })[cycle]
				nextHit = os.clock() + 2
				remote:FireClient(p, "Notice", "Incoming " .. side)
				local trainer = trainingDummy
				task.delay(0.5, function()
					if
						not ready(p)
						or s.drill ~= 2
						or trainer ~= trainingDummy
						or not body(trainer)
						or targetRoot.Parent ~= p.Character
					then
						return
					end
					local offset = origin.Position - targetRoot.Position
					if offset.Magnitude > 8 or offset.Magnitude < 0.01 then
						return
					end
					local hit = workspace:Raycast(origin.Position, -offset, params(trainer))
					if hit and hit.Instance:IsDescendantOf(p.Character) then
						damage(trainer, p, 6, side)
					end
				end)
			end
		end
		task.wait(0.25)
	end
	active = false
	if trainingDummy then
		states[trainingDummy] = nil
		trainingDummy:Destroy()
		trainingDummy = nil
	end
	template:Destroy()
end

if mode.Training then
	while true do
		status("Waiting for a trainee")
		local p = Players:GetPlayers()[1]
		if p then
			train(p)
		end
		task.wait(1)
	end
end

while true do
	if not matchRunning and #roster() >= mode.PerTeam * 2 then
		task.spawn(runMatch)
	else
		if not matchRunning then
			status("Waiting: " .. #roster() .. "/" .. mode.PerTeam * 2)
		end
	end
	task.wait(1)
end
