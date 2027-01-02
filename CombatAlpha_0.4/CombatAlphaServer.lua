local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Teams = game:GetService("Teams")
local Run = game:GetService("RunService")
local root = RS:WaitForChild("CombatAlpha")
local Config = require(root.Config)
local Extinction = require(root.Extinction)
local remote = root.Action
local A = require(root.Arsenal)
local Moves = require(root.Moves)
local Models = require(root.Models)
local Powers = require(root.Powers)
local Revival = require(root.Revival)
local profiles = require(root.Profiles).new()
local Movement = require(root.Movement)
local Dash = require(root.Dash)
local powerRuntime
local Cross = require(root.CrossServer)
local Competitive = require(root.Competitive)
local RankedRules = require(root.Ranked)
local transportRole = Cross.role()
local transport = transportRole and Cross.new(function(p, message)
	remote:FireClient(p, "Notice", message)
end)
local reservedMatch, reservedId
local lobbyEnabled = Config.Mode == "Lobby" and transportRole ~= "Match"
local mode = assert(Config.Modes[lobbyEnabled and "Duel" or Config.Mode], "Invalid combat mode")
local Lobby = require(root.Lobby)
local Rules = require(root.MatchRules)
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
local Catalog = require(root.Cosmetics)
local cosmetics = require(root.CosmeticStore).new()
local awardCrates
local releaseConfig = require(root.ReleaseConfig)
local shopOffers = require(root.ShopOffers)
if releaseConfig.Purchases then
	game:GetService("MarketplaceService").ProcessReceipt = function(receipt)
		local items = releaseConfig.Products[receipt.ProductId]
		if items and cosmetics.receipt(receipt.PlayerId, receipt.PurchaseId, items) then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
end
local Elimination = require(root.EliminationEffects)
local Parties = require(root.Parties)
local partyState = Parties.new()
local states = {}
local participants = {}
local active = false
local matchRunning = false
local scores = { Blue = 0, Red = 0 }
local trainingDummy
local extinction = {}
local revival
local recordKill
local tagModels = {}
local freeScores = {}
local matchKills = {}
local ballots, conduct = {}, {}
local surrenderWinner, rankedStarted
local queue = {}
local signs, lobbySpawn
local function cancelQueue(p)
	if transportRole == "Lobby" and not transport.cancel(p) then
		return false
	end
	for _, member in Parties.members(partyState, p) do
		queue[member] = nil
		member:SetAttribute("QueuedMode", nil)
	end
	return true
end
local function partyStatus(p)
	local members = Parties.members(partyState, p)
	for _, member in members do
		member:SetAttribute("PartyLeader", members[1].UserId)
		member:SetAttribute("PartySize", #members)
	end
end
local function partyEligible(p)
	return p.Parent == Players and p:GetAttribute("InLobby") and not participants[p] and not queue[p]
end
local function loadArena(nextMode)
	arena:Destroy()
	mode = nextMode
	arena = maps[mode.Map]:Clone()
	arena:SetAttribute("DeadshiftManaged", true)
	arena.Name = "ActiveCombatArena"
	arena.Parent = workspace
end
local function sendToLobby(p)
	p:SetAttribute("InTraining", false)
	p:SetAttribute("InLobby", true)
	p:SetAttribute("SpectateAllowed", false)
	p:SetAttribute("Locked", true)
	p.Neutral = true
	p.Team = nil
	local c = p.Character
	if c then
		c:PivotTo(CFrame.new(lobbySpawn))
	end
end
local function status(msg)
	root:SetAttribute("SoloMode", mode.Solo == true)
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
	return active and participants[p] and not p:GetAttribute("DownedUntil") and body(p) ~= nil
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
	if victim and (mode.Solo or victim.Team ~= p.Team) and victim ~= p and participants[victim] then
		return victim, hit
	end
	return nil, hit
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
			local continuing = attackerState.practiceTarget == v and time - (attackerState.practiceAt or 0) <= 1.2
			attackerState.practiceTotal = (continuing and attackerState.practiceTotal or 0) + amount
			attackerState.practiceAt = time
			attackerState.practiceTarget = v
			remote:FireClient(
				p,
				"Notice",
				string.format("%.1f damage • %.1f combo", amount, attackerState.practiceTotal)
			)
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
			if revival and revival.hit(p, v, amount * reduction) then
				return true
			end
			vh:TakeDamage(amount * reduction)
			if vh.Health <= 0 then
				recordKill(p, v, vr.Position)
			end
		end
		if vs.guardMeter == 0 then
			setGuard(v, vs, nil)
			vs.brokenUntil = now + 0.8
			v:SetAttribute("GuardBreakEnd", workspace:GetServerTimeNow() + 0.8)
			-- Restore enough stamina after the break to defend again.
			remote:FireClient(v, "Notice", "GUARD BROKEN")
		elseif perfect then
			v:SetAttribute("ParryEnd", workspace:GetServerTimeNow() + 0.15)
			remote:FireClient(v, "Notice", "PERFECT BLOCK")
		else
			remote:FireClient(v, "Notice", "BLOCKED")
		end
		return
	end
	landed()
	if amount > 0 then
		if revival and revival.hit(p, v, amount) then
			return true
		end
		vh:TakeDamage(amount)
		if vh.Health <= 0 then
			recordKill(p, v, vr.Position)
		end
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
	for _, slot in A.Slots do
		p:SetAttribute("Part_" .. slot, s.parts[slot])
	end
	p:SetAttribute("Zoom", s.stats.Zoom)
	p:SetAttribute("Ready", s.stats.Ready)
	p:SetAttribute("ADS", s.stats.ADS)
	p:SetAttribute("Weapon", s.weapon)
	p:SetAttribute("Stance", s.stance)
	local selected = s.cosmetics and s.cosmetics.equipped or Catalog.Defaults
	for category, id in selected do
		p:SetAttribute("Cosmetic_" .. category, id)
	end
	if s.gun == "Gatehouse" then
		require(root.GateDelivery)(p, s.parts)
	end
	Models.equip(p.Character, s.stance and "Hands" or s.weapon, s.stats, s.parts, selected)
end
local function refreshCosmetics(p, profile)
	profile = profile or cosmetics.load(p.UserId)
	if profile and states[p] then
		states[p].cosmetics = profile
		if p.Character and states[p].weapon then
			publish(p, states[p])
		end
		remote:FireClient(p, "CosmeticProfile", cosmetics.view(profile), true)
	end
end
require(root.TradeRuntime)(remote, cosmetics, refreshCosmetics)
awardCrates = require(root.CrateRuntime)(remote, cosmetics, refreshCosmetics)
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
-- Cosmetic telemetry only. Gameplay timers and validated state stay independent.
local function pose(p, id, startup, duration)
	p:SetAttribute("PoseStartup", startup)
	p:SetAttribute("PoseDuration", duration)
	p:SetAttribute("Pose", id)
	p:SetAttribute("MotionStart", workspace:GetServerTimeNow())
end
local function reset(p)
	p:SetAttribute("SecondChanceMode", mode.SecondChance == true)
	if revival then
		revival.reset(p, state(p).secondChanceUsed)
	end
	p:SetAttribute("TrickUntil", nil)
	state(p).trickUsed = nil
	local s = state(p)
	s.eliminated = false
	s.streak = 0
	p:SetAttribute("Killstreak", 0)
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
	s.visualWall = 0
	p:SetAttribute("WallSide", 0)
	p:SetAttribute("Pose", "")
	s.wallNormal = nil
	s.jumped = false
	s.lastBlock = 0
	s.ccUntil = 0
	s.wallUntil = 0
	s.dash = s.dash or Dash.state()
	Dash.finish(s.dash, os.clock())
	p:SetAttribute("DashReadyAt", workspace:GetServerTimeNow() + Dash.remaining(s.dash, os.clock()))
	s.dashRoot = nil
	p:SetAttribute("DashStatus", Dash.label(s.dash, os.clock()))
	s.slide = nil
	s.carryUntil = 0
	p:SetAttribute("Sliding", false)
	s.brokenUntil = 0
	p:SetAttribute("ParryEnd", nil)
	p:SetAttribute("GuardBreakEnd", nil)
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
local function endDash(p, s)
	local r = s.dashRoot
	if r and r.Parent then
		r.AssemblyLinearVelocity = Vector3.yAxis * r.AssemblyLinearVelocity.Y
		if r:CanSetNetworkOwnership() and os.clock() > s.impulseUntil then
			r:SetNetworkOwnershipAuto()
		end
	end
	s.dashRoot = nil
	Dash.finish(s.dash, os.clock())
	p:SetAttribute("DashReadyAt", workspace:GetServerTimeNow() + Dash.remaining(s.dash, os.clock()))
	p:SetAttribute("DashStatus", Dash.label(s.dash, os.clock()))
end
local function moveDash(p, s, r, c, distance)
	local delta = s.dashDirection * distance
	local ray = params(c)
	ray.RespectCanCollide = true
	local hit = workspace:Blockcast(r.CFrame, Vector3.new(3, 4, 3), delta, ray)
	local amount = Dash.sweptDistance(distance, hit and hit.Distance)
	-- Preserve gravity and existing vertical momentum; repeated dashes cannot hover.
	r.AssemblyLinearVelocity = Vector3.yAxis * r.AssemblyLinearVelocity.Y
	if amount > 0 then
		c:PivotTo(c:GetPivot() + s.dashDirection * amount)
	end
	s.anchor = r.CFrame
	s.distanceBudget = 12
	s.dashDistance += amount
	if hit then
		endDash(p, s)
	end
end
local function spawn(p, side, i, spawnSide)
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
	local marker = arena.Spawns:FindFirstChild((spawnSide or side).Name .. i)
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
		if p.Parent and p.Team == t and not p:GetAttribute("DownedUntil") and body(p) then
			n += 1
		end
	end
	return n
end
local function roster()
	local a = {}
	for _, player in Players:GetPlayers() do
		if not lobbyEnabled and not player:GetAttribute("AwaitRematch") then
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

local reconnectSlots = {}
local reservedRoster
local function selectionRoster()
	local list = {}
	for p in participants do
		table.insert(list, { Player = p, Team = p.Team, Power = state(p).power })
	end
	for _, slot in reconnectSlots do
		if slot.expires > os.clock() then
			table.insert(list, { Team = slot.team, Power = slot.state.power })
		end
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
	if not Powers.Definitions[id] or (not mode.Solo and not Powers.choose(list, record, id, true)) then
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
			if other ~= p and (mode.Solo or other.Team ~= p.Team) then
				table.insert(list, other)
			end
		end
		if trainingDummy then
			table.insert(list, trainingDummy)
		end
		return list
	end,
})
recordKill = function(p, v, position)
	if not active or not participants[p] or not participants[v] or p == v or (not mode.Solo and p.Team == v.Team) then
		return
	end
	local attacker = state(p)
	local confirmed, announcement = Elimination.confirm(attacker, state(v))
	if not confirmed then
		return
	end
	local userKey = tostring(p.UserId)
	matchKills[userKey] = (matchKills[userKey] or 0) + 1
	if attacker.trickShot then
		remote:FireClient(p, "Streak", "AERIAL SHIFT")
	end
	p:SetAttribute("Killstreak", attacker.streak)
	v:SetAttribute("Killstreak", 0)
	local selected = attacker.cosmetics and attacker.cosmetics.equipped or Catalog.Defaults
	remote:FireAllClients("CosmeticFX", position, selected.Elimination)
	if announcement then
		remote:FireClient(p, "Streak", announcement)
	end
	if not mode.Target then
		return
	end
	if mode.Tags then
		local tag = { team = v.Team.Name, consumed = false }
		local token = Instance.new("Part")
		token.Name = "Confirmation tag"
		token.Size = Vector3.new(1.25, 0.35, 1.25)
		token.Position = position
		token.Anchored = true
		token.CanCollide = false
		token.CanQuery = false
		token.Material = Enum.Material.Neon
		token.Color = v.Team.TeamColor.Color
		token.Parent = arena
		tagModels[token] = true
		token.Touched:Connect(function(part)
			local model = part:FindFirstAncestorOfClass("Model")
			local collector = model and Players:GetPlayerFromCharacter(model)
			if not active or not collector or not ready(collector) then
				return
			end
			local _, r = body(collector)
			if not r or (r.Position - token.Position).Magnitude > 5 then
				return
			end
			if Rules.collect(tag, collector.Team.Name) then
				scores[collector.Team.Name] += 1
			end
			if tag.consumed then
				tagModels[token] = nil
				token:Destroy()
			end
		end)
		task.delay(18, function()
			if tagModels[token] then
				tagModels[token] = nil
				token:Destroy()
			end
		end)
	elseif mode.Solo then
		local key = tostring(p.UserId)
		freeScores[key] = (freeScores[key] or 0) + 1
		p:SetAttribute("Eliminations", freeScores[key])
	else
		scores[p.Team.Name] += 1
	end
end

local function objectivePart(name, position, size, color)
	local marker = Instance.new("Part")
	marker.Name = name
	marker.Position = position
	marker.Size = size
	marker.Color = color
	marker.Material = Enum.Material.Neon
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.Parent = arena
	return marker
end

local function waitForRoundRoster(required)
	if rosterPresent(required) then
		return true
	end
	if not reservedRoster then
		return false
	end
	local deadline = os.clock() + 120
	while not rosterPresent(required) and os.clock() < deadline do
		for _, slot in reconnectSlots do
			if os.clock() >= slot.expires then
				return false
			end
		end
		status("Waiting for reserved players • " .. math.ceil(deadline - os.clock()) .. "s")
		task.wait(1)
	end
	return rosterPresent(required)
end
-- Respawn modes keep their clock running while a roster member reconnects.
local function rosterAvailable(required)
	if rosterPresent(required) then
		return true
	end
	if not reservedRoster then
		return false
	end
	local accounted = 0
	for p in participants do
		if p.Parent == Players then
			accounted += 1
		end
	end
	if accounted == 0 then
		return false
	end
	for _, slot in reconnectSlots do
		if os.clock() < slot.expires then
			accounted += 1
		end
	end
	return accounted == required
end

local function bombRound(attack, defense, required)
	local planted, detonation, defused
	local sites = {}
	local holds = {}
	local deadline = os.clock() + mode.RoundSeconds
	for index, x in { -58, 58 } do
		local site = objectivePart(
			index == 1 and "Site A" or "Site B",
			Vector3.new(x, 0.3, 0),
			Vector3.new(12, 0.25, 12),
			Color3.fromRGB(239, 187, 77)
		)
		table.insert(sites, site)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Plant objective"
		prompt.ObjectText = site.Name
		prompt.HoldDuration = 2
		prompt.MaxActivationDistance = 7
		prompt.Parent = site
		local function eligible(p)
			if
				not ready(p)
				or not prompt.Enabled
				or (planted and (planted ~= site or p.Team ~= defense))
				or (not planted and p.Team ~= attack)
			then
				return false
			end
			local _, r, c = body(p)
			local delta = site.Position - r.Position
			return delta.Magnitude <= 8 and not workspace:Raycast(r.Position, delta * 0.85, params(c))
		end
		prompt.PromptButtonHoldBegan:Connect(function(p)
			if eligible(p) then
				holds[p] = { site = site, start = os.clock(), duration = prompt.HoldDuration, valid = eligible }
			end
		end)
		prompt.PromptButtonHoldEnded:Connect(function(p)
			local hold = holds[p]
			if hold and hold.site == site then
				if os.clock() - hold.start + 0.1 < hold.duration then
					holds[p] = nil
				else
					hold.ended = os.clock()
				end
			end
		end)
		prompt.Triggered:Connect(function(p)
			local hold = holds[p]
			holds[p] = nil
			if not hold or hold.site ~= site or os.clock() - hold.start + 0.1 < hold.duration or not eligible(p) then
				return
			end
			local _, r, c = body(p)
			local delta = site.Position - r.Position
			if delta.Magnitude > 8 or workspace:Raycast(r.Position, delta * 0.85, params(c)) then
				return
			end
			local now = os.clock()
			if not planted and p.Team == attack and now < deadline then
				planted = site
				detonation = now + 40
				prompt.ActionText = "Defuse objective"
				prompt.HoldDuration = 4
				for _, other in sites do
					if other ~= site then
						other.ProximityPrompt.Enabled = false
					end
				end
			elseif planted == site and p.Team == defense and now < detonation then
				defused = true
				prompt.Enabled = false
			end
		end)
	end
	local winner
	while rosterAvailable(required) do
		local now = os.clock()
		for player, hold in holds do
			if
				not hold.valid(player)
				or (hold.ended and now - hold.ended > 0.3)
				or now - hold.start > hold.duration + 2
			then
				holds[player] = nil
			end
		end
		local outcome = Rules.bombResult(alive(attack), alive(defense), now, deadline, detonation, defused)
		if outcome then
			winner = outcome == "Attack" and attack or defense
			break
		end
		status(
			attack.Name
				.. " attacks • "
				.. (planted and "Defuse " or "Plant ")
				.. math.ceil((detonation or deadline) - now)
				.. "s"
		)
		task.wait(0.2)
	end
	for _, site in sites do
		site:Destroy()
	end
	return winner
end

local function payloadLeg(players, attack, required)
	local routeStart = Vector3.new(64, 3, -65)
	local routeEnd = Vector3.new(64, 3, 65)
	local vehicle = objectivePart("Escort vehicle", routeStart, Vector3.new(10, 5, 14), Color3.fromRGB(80, 104, 110))
	vehicle.Material = Enum.Material.Metal
	local checkpoint = {}
	for i = 1, 3 do
		checkpoint[i] = objectivePart(
			"Checkpoint " .. i,
			routeStart:Lerp(routeEnd, i / 3) - Vector3.yAxis * 2.5,
			Vector3.new(16, 0.2, 3),
			Color3.fromRGB(69, 205, 199)
		)
	end
	local start = os.clock()
	local progress = 0
	local last = start
	local deadAt = {}
	while rosterAvailable(required) do
		local now = os.clock()
		local push, contest = false, false
		for i, p in ipairs(players) do
			if not participants[p] then
				continue
			end
			local _, r = body(p)
			if r then
				deadAt[p] = nil
				if (r.Position - vehicle.Position).Magnitude <= 13 then
					if p.Team == attack then
						push = true
					else
						contest = true
					end
				end
			else
				deadAt[p] = deadAt[p] or now
				if now - deadAt[p] >= 3 then
					deadAt[p] = nil
					spawn(p, p.Team, (i - 1) % mode.PerTeam + 1, p.Team == attack and red or blue)
				end
			end
		end
		local elapsed = now - start
		local advanced, ended = Rules.payloadStep(progress, now - last, push, contest, elapsed, mode.RoundSeconds)
		if advanced ~= progress then
			progress = advanced
			vehicle.Position = routeStart:Lerp(routeEnd, progress)
		end
		last = now
		if ended then
			break
		end
		status(
			string.format(
				"%s escorts • %d%% • checkpoint %d/3 • %s",
				attack.Name,
				math.floor(progress * 100),
				math.floor(progress * 3),
				elapsed >= mode.RoundSeconds and "OVERTIME" or tostring(math.ceil(mode.RoundSeconds - elapsed)) .. "s"
			)
		)
		task.wait(0.15)
	end
	vehicle:Destroy()
	for _, marker in checkpoint do
		marker:Destroy()
	end
	return progress, os.clock() - start
end

local function payloadMatch(players, required)
	local results = {}
	for _, side in { blue, red } do
		if not rosterAvailable(required) then
			return "Match cancelled"
		end
		active = false
		for i, p in ipairs(players) do
			if participants[p] then
				spawn(p, p.Team, (i - 1) % mode.PerTeam + 1, p.Team == side and red or blue)
			end
		end
		for t = 20, 1, -1 do
			if not rosterAvailable(required) then
				return "Match cancelled"
			end
			status(side.Name .. " escorts • Prepare " .. t)
			task.wait(1)
		end
		active = true
		local distance, time = payloadLeg(players, side, required)
		results[side.Name] = { distance = distance, time = time }
	end
	if not rosterAvailable(required) then
		return "Match cancelled"
	end
	local winner = Rules.escort(results.Blue, results.Red)
	return winner == "Draw" and winner or winner .. " wins escort"
end

local function respawnMatch(players, required)
	extinction = {}
	root:SetAttribute("ExtinctionEnabled", Extinction.eligible(mode, reservedMatch and reservedMatch.mode == "Ranked"))
	root:SetAttribute("ExtinctionUntil", nil)

	local deadAt = {}
	freeScores = {}
	for i, p in ipairs(players) do
		if not participants[p] then
			continue
		end
		local side = p.Team
		local index = (i - 1) % mode.PerTeam + 1

		spawn(p, side, index)
		p:SetAttribute("Eliminations", 0)
		freeScores[tostring(p.UserId)] = 0
	end
	for i = 20, 1, -1 do
		if not rosterAvailable(required) then
			return "Match cancelled"
		end
		status("Prepare • " .. i)
		task.wait(1)
	end
	local deadline = os.clock() + mode.RoundSeconds
	local winner
	active = true
	while rosterAvailable(required) or (extinction.used and not extinction.resolved) do
		local now = os.clock()
		if Extinction.resolve(extinction, now) then
			winner = extinction.winner
			for target in participants do
				if target.UserId ~= extinction.owner and (mode.Solo or target.Team.Name ~= winner) then
					local hum = body(target)
					if hum then
						state(target).eliminated = true
						state(target).streak = 0
						target:SetAttribute("Killstreak", 0)
						hum.Health = 0
					end
				end
			end
			remote:FireAllClients("ExtinctionBlast")
			break
		end
		winner = not extinction.used and Rules.winner(mode.Solo and freeScores or scores, mode.Target, now >= deadline)
			or nil
		if winner then
			break
		end
		for i, p in ipairs(players) do
			if not participants[p] or not p.Parent or body(p) then
				deadAt[p] = nil
				continue
			end
			deadAt[p] = deadAt[p] or now
			if now - deadAt[p] >= 3 then
				deadAt[p] = nil
				spawn(p, p.Team, (i - 1) % mode.PerTeam + 1)
			end
		end
		status(
			(mode.Solo and "Free-for-all" or mode.Tags and "Kill Confirmed" or "Deathmatch")
				.. " • "
				.. math.max(0, math.ceil(deadline - now))
				.. "s"
		)
		task.wait(0.25)
	end
	active = false
	root:SetAttribute("ExtinctionEnabled", false)
	root:SetAttribute("ExtinctionUntil", nil)
	for player in participants do
		state(player).streak = 0
		player:SetAttribute("Killstreak", 0)
	end
	for token in pairs(tagModels) do
		token:Destroy()
	end
	table.clear(tagModels)
	if winner == "Draw" then
		return "Draw"
	end
	if not winner then
		return "Match cancelled"
	end
	local player = mode.Solo and Players:GetPlayerByUserId(tonumber(winner))
	return (player and player.DisplayName or winner) .. " wins"
end

local function runMatch(selected)
	if matchRunning then
		return
	end
	matchRunning = true
	table.clear(matchKills)
	scores = { Blue = 0, Red = 0 }
	participants = {}
	local a = selected or roster()
	local n = mode.PerTeam
	reservedRoster = reservedMatch and a or nil
	for i = 1, n * 2 do
		local p = a[i]
		if p then
			participants[p] = true
			p.Team = i <= n and blue or red
			p:SetAttribute("InLobby", false)
			p:SetAttribute("SpectateAllowed", not mode.Target and not mode.Payload and not mode.Training)
			queue[p] = nil
			p:SetAttribute("QueuedMode", nil)
			state(p).power = Powers.Order[(i - 1) % n + 1]
			state(p).locked = false
			p:SetAttribute("Locked", false)
		end
	end
	for _, p in ipairs(a) do
		if not participants[p] then
			p.Neutral = true
		end
	end
	local result
	if mode.Target then
		result = respawnMatch(a, n * 2)
	elseif mode.Payload then
		result = payloadMatch(a, n * 2)
	end
	local round = 0
	local rankedResult
	local infrastructureFailure = false
	local ranked = reservedMatch and reservedMatch.mode == "Ranked"
	rankedStarted = ranked and os.clock() or nil
	surrenderWinner = nil
	table.clear(ballots)
	table.clear(conduct)
	root:SetAttribute("CompetitiveCamera", ranked == true)
	while
		not mode.Target
		and not mode.Payload
		and (ranked and not rankedResult or not ranked and scores.Blue < mode.Wins and scores.Red < mode.Wins)
	do
		if not waitForRoundRoster(n * 2) then
			break
		end
		active = false
		local bi, ri = 0, 0
		for _, p in ipairs(a) do
			if p.Parent and participants[p] then
				state(p).secondChanceUsed = false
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
		if not waitForRoundRoster(n * 2) then
			break
		end
		-- Admission during preparation can replace a Player after the initial spawn loop.
		-- Deploy missing characters only before combat opens.
		local deployed = true
		for i, p in ipairs(a) do
			if participants[p] and not body(p) then
				spawn(p, p.Team, (i - 1) % n + 1)
				if not body(p) then
					deployed = false
				end
			end
		end
		if not deployed then
			infrastructureFailure = true
			break
		end
		if not rosterPresent(n * 2) then
			continue
		end
		for p in participants do
			state(p).locked = true
			p:SetAttribute("Locked", true)
		end
		active = true
		round += 1
		local blueLeft, redLeft
		if mode.Bomb then
			local attack = round % 2 == 1 and blue or red
			local defense = attack == blue and red or blue
			local winner = bombRound(attack, defense, n * 2)
			blueLeft = winner == blue and 1 or 0
			redLeft = winner == red and 1 or 0
		else
			local deadline = os.clock() + mode.RoundSeconds
			while
				alive(blue) > 0
				and alive(red) > 0
				and not surrenderWinner
				and os.clock() < deadline
				and (reservedRoster or rosterPresent(n * 2))
			do
				status("FIGHT  |  " .. math.max(0, math.ceil(deadline - os.clock())) .. "s")
				task.wait(0.25)
			end
			blueLeft, redLeft = alive(blue), alive(red)
		end
		if revival then
			revival.finalize()
		end
		active = false
		if surrenderWinner then
			rankedResult = surrenderWinner
			break
		end
		if not waitForRoundRoster(n * 2) then
			break
		end
		if blueLeft > redLeft then
			scores.Blue += 1
			status("Blue wins round")
		elseif redLeft > blueLeft then
			scores.Red += 1
			status("Red wins round")
		else
			status("Draw — replay round")
		end
		if ranked then
			rankedResult = RankedRules.finish(scores.Blue, scores.Red, round)
		end
		task.wait(3)
	end
	reservedRoster = nil
	if ranked and round >= 1 then
		for user, slot in reconnectSlots do
			if os.clock() >= slot.expires then
				conduct[tostring(user)] = "Absent"
			end
		end
	end
	table.clear(reconnectSlots)
	rankedStarted = nil
	if ranked and not infrastructureFailure and not rankedResult and round >= 1 then
		local counts = { Blue = 0, Red = 0 }
		for p in participants do
			if p.Parent == Players then
				counts[p.Team.Name] += 1
			end
		end
		if counts.Blue == 4 and counts.Red < 4 then
			rankedResult = "Blue"
		elseif counts.Red == 4 and counts.Blue < 4 then
			rankedResult = "Red"
		end
	end
	if rankedResult then
		result = rankedResult == "Draw" and "Draw" or rankedResult .. " wins ranked"
		Competitive.record(reservedId, reservedMatch, rankedResult, table.clone(conduct))
	end
	status(
		result
			or (
				scores.Blue >= mode.Wins and "BLUE WINS MATCH"
				or scores.Red >= mode.Wins and "RED WINS MATCH"
				or "Match ended"
			)
	)
	active = false
	if
		not mode.Training
		and ((result and result ~= "Match cancelled") or (mode.Wins and math.max(scores.Blue, scores.Red) >= mode.Wins))
	then
		awardCrates(participants, table.clone(matchKills))
	end
	if reservedMatch then
		participants = {}
		transport.finish(reservedId)
		for _ = 1, 3 do
			local players = Players:GetPlayers()
			if #players == 0 then
				break
			end
			transport.returnLobby(players)
			task.wait(5)
		end
		status("Return to lobby unavailable • rejoin the experience")
		return
	end
	for player in participants do
		local previous
		if lobbyEnabled then
			for id, definition in Config.Modes do
				if definition == mode then
					previous = id
					break
				end
			end
		end
		state(player).rematchMode = previous
		player:SetAttribute("AwaitRematch", not lobbyEnabled or previous ~= nil)
		if lobbyEnabled then
			sendToLobby(player)
			if player.Character then
				local hum = player.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					hum.WalkSpeed = 16
				else
					task.spawn(function()
						pcall(function()
							player:LoadCharacterAsync()
						end)
						sendToLobby(player)
					end)
				end
			end
		elseif player.Character then
			player.Character:Destroy()
		end
	end
	participants = {}
	task.wait(5)
	matchRunning = false
	root:SetAttribute("CompetitiveCamera", false)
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
	if action == "DashRelease" then
		if s.dash and s.dash.started then
			endDash(p, s)
		end
		return
	end
	if s.inputCount > 45 then
		return
	end
	if action == "PreviewGatehouse" then
		if cooldown(s, "PreviewGatehouse", 0.20) and A.calculate("Gatehouse", a) then
			require(root.GateDelivery)(p, a)
		end
		return
	end
	if action == "Surrender" then
		if not participants[p] or not cooldown(s, "Surrender", 2) then
			return
		end
		if
			rankedStarted
			and active
			and participants[p]
			and not surrenderWinner
			and os.clock() - rankedStarted >= 120
		then
			local count = RankedRules.vote(ballots, p.Team.Name, p.UserId, os.clock())
			if count then
				for member in participants do
					if member.Team == p.Team then
						remote:FireClient(member, "Notice", string.format("Surrender • %d/4 votes within 30s", count))
					end
				end
				if count == 4 then
					surrenderWinner = p.Team == blue and "Red" or "Blue"
				end
			end
		elseif participants[p] then
			remote:FireClient(p, "Notice", "Vote during a live ranked round after two minutes")
		end
		return
	end
	if action == "Extinction" then
		if
			active
			and participants[p]
			and ready(p)
			and Extinction.eligible(mode, reservedMatch and reservedMatch.mode == "Ranked")
		then
			if Extinction.activate(extinction, p.UserId, state(p).streak or 0, os.clock()) then
				extinction.winner = mode.Solo and tostring(p.UserId) or p.Team.Name
				local _, launchRoot = body(p)
				root:SetAttribute("ExtinctionOrigin", launchRoot.Position)
				root:SetAttribute("ExtinctionUntil", workspace:GetServerTimeNow() + Extinction.Warning)
			end
		end
		return
	end
	if action == "RequestHelp" then
		if active and participants[p] and p:GetAttribute("DownedUntil") and cooldown(s, "HelpPing", 5) then
			for ally in participants do
				if ally ~= p and ally.Team == p.Team then
					remote:FireClient(ally, "ReviveHelp", p)
				end
			end
		end
		return
	end
	if action == "SecondChance" then
		if
			Config.SecondChance.StudioPreview
			and Run:IsStudio()
			and mode.SecondChance
			and not (reservedMatch and reservedMatch.mode == "Ranked")
			and active
			and participants[p]
			and not body(p)
			and s.eliminated
			and not s.secondChanceUsed
		then
			s.secondChanceUsed = true
			spawn(p, p.Team, 1)
			remote:FireClient(p, "Notice", "Studio-only Second Chance preview. No purchase occurred.")
			return
		end
		remote:FireClient(
			p,
			"Notice",
			"Second Chance payments unavailable: product and published-server verification required."
		)
		return
	end
	if action == "Capture" or action == "ReleaseCapture" or action == "EscapeCapture" then
		if
			revival
			and active
			and participants[p]
			and (
				action ~= "Capture"
				or (
					s.weapon == "Gun"
					and not s.stance
					and not s.pending
					and not s.strike
					and not s.guard
					and time >= (s.recoveryUntil or 0)
				)
			)
		then
			revival.action(p, action)
		end
		return
	end
	if mode.Training and action == "Drill" and ready(p) and cooldown(s, "Drill", 0.4) then
		s.drill = ((s.drill or 0) + 1) % 3
		p:SetAttribute("Drill", ({ "Stand", "Move", "Guard" })[s.drill + 1])
		return
	end
	if
		action == "ReconnectMatch"
		and transportRole == "Lobby"
		and cooldown(s, "ReconnectMatch", 10)
		and p:GetAttribute("InLobby")
		and not queue[p]
	then
		if not transport.reconnect(p) then
			remote:FireClient(p, "Notice", "No reserved match found")
		end
		return
	end
	if
		action == "RankedQueue"
		and transportRole == "Lobby"
		and Competitive.active()
		and cooldown(s, "RankedQueue", 5)
	then
		local members = table.clone((Parties.members(partyState, p)))
		local season = Competitive.season()
		local function eligible()
			local current = Parties.members(partyState, p)
			if current[1] ~= p or #members > 4 or #members ~= #current then
				return false
			end
			for i, member in members do
				if current[i] ~= member or not partyEligible(member) then
					return false
				end
			end
			return true
		end
		if not eligible() then
			return
		end
		local total, lo, hi = 0, math.huge, -math.huge
		for _, member in members do
			local profile = Competitive.load(member.UserId, season)
			if not profile then
				remote:FireClient(p, "Notice", "Rating storage unavailable")
				return
			end
			if (profile.restrictedUntil or 0) > os.time() then
				remote:FireClient(p, "Notice", "A party member has a temporary ranked queue restriction")
				return
			end
			total += profile.mmr
			lo, hi = math.min(lo, profile.mmr), math.max(hi, profile.mmr)
		end
		if hi - lo > RankedRules.PartyGap then
			remote:FireClient(p, "Notice", "Party ratings exceed the ranked queue limit")
			return
		end
		if eligible() and transport.join(members, "Ranked", total / #members, eligible) then
			for _, member in members do
				queue[member] = "Ranked"
				member:SetAttribute("QueuedMode", "Ranked")
			end
		end
		return
	end
	if
		action == "RankedProfile"
		and transportRole == "Lobby"
		and Competitive.active()
		and cooldown(s, "RankedProfile", 10)
	then
		local season = Competitive.season()
		local profile = Competitive.load(p.UserId, season)
		if profile and p.Parent == Players then
			local top = Competitive.top()
			remote:FireClient(p, "RankedProfile", {
				label = RankedRules.rank(profile.rp, profile.played),
				rp = profile.rp,
				played = profile.played,
				wins = profile.wins,
				restrictedUntil = profile.restrictedUntil,
				peak = profile.peak,
				history = profile.history,
				season = season,
				top = top,
			})
		end
		return
	end
	if action == "LeaveQueue" and lobbyEnabled then
		cancelQueue(p)
		return
	end
	if
		action == "Party"
		and lobbyEnabled
		and not participants[p]
		and p:GetAttribute("InLobby")
		and cooldown(s, "Party", 0.5)
	then
		if a == "Leave" then
			cancelQueue(p)
			local members = table.clone((Parties.members(partyState, p)))
			Parties.leave(partyState, p)
			for _, member in members do
				partyStatus(member)
			end
		elseif a == "Decline" then
			partyState.invites[p] = nil
			p:SetAttribute("PartyInvite", "")
		elseif a == "Accept" and partyEligible(p) then
			if Parties.accept(partyState, p, time, partyEligible) then
				partyStatus(p)
			end
			p:SetAttribute("PartyInvite", "")
		elseif
			(a == "Invite" or a == "Transfer")
			and type(b) == "number"
			and b ~= 0
			and b > -1e15
			and b < 1e15
			and b % 1 == 0
		then
			local guest = Players:GetPlayerByUserId(b)
			if guest and partyEligible(p) and partyEligible(guest) then
				if a == "Invite" and Parties.invite(partyState, p, guest, time) then
					guest:SetAttribute("PartyInvite", p.DisplayName)
					local invite = partyState.invites[guest]
					task.delay(30, function()
						if partyState.invites[guest] == invite then
							partyState.invites[guest] = nil
							guest:SetAttribute("PartyInvite", "")
						end
					end)
				elseif a == "Transfer" and Parties.transfer(partyState, p, guest) then
					partyStatus(p)
				end
			end
		end
		return
	end
	if action == "ExitTraining" and lobbyEnabled and mode.Training and participants[p] then
		p:SetAttribute("InTraining", false)
		return
	end
	if action == "Rematch" and p:GetAttribute("AwaitRematch") then
		if lobbyEnabled then
			if not partyEligible(p) or not s.rematchMode then
				return
			end
			local members = Parties.members(partyState, p)
			local config = Config.Modes[s.rematchMode]
			if not config or #members > (config.Solo and 1 or config.PerTeam) then
				return
			end
			queue[p] = s.rematchMode
			p:SetAttribute("QueuedMode", s.rematchMode)
		end
		p:SetAttribute("AwaitRematch", false)
		return
	end
	if action == "TrainingCosmetics" and mode.Training and ready(p) then
		remote:FireClient(p, "OpenCosmetics", "Locker")
		return
	end
	if action == "CosmeticProfile" and not s.cosmeticBusy and cooldown(s, "CosmeticProfile", 5) then
		s.cosmeticBusy = true
		s.cosmetics = cosmetics.load(p.UserId)
		if s.cosmetics and not s.cosmetics.owned.rankedPrism then
			local season = Competitive.reward(p.UserId)
			if season and cosmetics.receipt(p.UserId, "rank:" .. season, { "rankedPrism" }) then
				s.cosmetics = cosmetics.load(p.UserId) or s.cosmetics
			end
		end
		s.cosmeticBusy = false
		if p.Parent ~= Players then
			return
		end
		if s.weapon then
			publish(p, s)
		end
		remote:FireClient(
			p,
			"CosmeticProfile",
			s.cosmetics and cosmetics.view(s.cosmetics) or { equipped = Catalog.Defaults, owned = {} },
			s.cosmetics ~= nil
		)
		return
	end
	if
		action == "ShopPurchase"
		and releaseConfig.Purchases
		and p:GetAttribute("InLobby")
		and cooldown(s, "ShopPurchase", 5)
	then
		local profile = cosmetics.load(p.UserId)
		local offer = profile and shopOffers.lookup(releaseConfig, a, profile.owned, os.time())
		if offer and p.Parent == Players and p:GetAttribute("InLobby") then
			local ok = pcall(function()
				game:GetService("MarketplaceService"):PromptProductPurchase(p, offer.product)
			end)
			if not ok then
				remote:FireClient(p, "Notice", "Roblox checkout unavailable")
			end
		end
		return
	end
	if action == "SaveSettings" and not s.cosmeticBusy and s.cosmetics and cooldown(s, "SaveSettings", 2) then
		s.cosmeticBusy = true
		local saved = cosmetics.updateSettings(p.UserId, s.cosmetics, a)
		s.cosmeticBusy = false
		if saved then
			s.cosmetics = saved
		elseif p.Parent == Players then
			remote:FireClient(p, "Notice", "Settings save unavailable")
		end
		return
	end
	if action == "EquipCosmetic" and not s.cosmeticBusy and cooldown(s, "EquipCosmetic", 0.6) then
		local allowed = (not active) or not participants[p] or mode.Training
		if not allowed or not s.cosmetics or not Catalog.selection(s.cosmetics.owned, a, b) then
			return
		end
		s.cosmeticBusy = true
		local saved = cosmetics.equip(p.UserId, s.cosmetics, a, b)
		s.cosmeticBusy = false
		if p.Parent ~= Players then
			return
		end
		if not saved then
			remote:FireClient(p, "CosmeticSaveFailed")
			return
		end
		s.cosmetics = saved
		if s.weapon then
			publish(p, s)
		end
		remote:FireClient(p, "CosmeticProfile", cosmetics.view(saved), true)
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
		if
			mode.Training
			and (not participants[p] or not s.dash or s.strike or s.pending or time < s.recoveryUntil or s.dash.started)
		then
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
		remote:FireClient(p, "PowerConfirmed")
		return
	end
	if
		action == "Build"
		and (not active or (mode.Training and participants[p]) or (lobbyEnabled and not participants[p]))
	then
		if (not s.locked and not (lobbyEnabled and not participants[p])) or s.loading then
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
		if
			active
			and participants[p]
			and (not s.dash or s.pending or s.strike or s.guard or s.dash.started or not ready(p))
		then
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
	if revival then
		revival.cancel(p)
	end
	local h, r, c = body(p)
	local now = os.clock()
	local g = s.stats
	if p:GetAttribute("CarryingUntil") and action ~= "Shoot" and action ~= "ADS" and action ~= "Reload" then
		return
	end
	if action == "TrickShot" then
		if
			h.FloorMaterial == Enum.Material.Air
			and s.weapon == "Gun"
			and not s.stance
			and not s.pending
			and not s.guard
			and not s.trickUsed
			and not s.dash.started
			and not s.slide
			and not p:GetAttribute("CarryingUntil")
		then
			s.trickUsed = true
			p:SetAttribute("TrickUntil", workspace:GetServerTimeNow() + 0.85)
		end
		return
	end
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
		if s.slide or s.strike or s.dash.started or now < math.max(s.brokenUntil, s.recoveryUntil) then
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
			pose(p, "Feint", 0.075, 0.22)
			p:SetAttribute("Action", "")
			p:SetAttribute("AttackDirection", "")
		end
		return
	end
	if s.guard or s.strike or s.dash.started or now < math.max(s.recoveryUntil, s.brokenUntil) then
		return
	end
	if s.slide then
		if action == "SlideJump" and now - s.slide.start < Movement.Duration then
			local speed = Movement.jumpCarry(s.slide.sprint, Movement.slideSpeed(s.slide.sprint, now - s.slide.start))
			r.AssemblyLinearVelocity = s.slide.direction * speed + Vector3.yAxis * math.min(h.JumpPower, 50)
			h:ChangeState(Enum.HumanoidStateType.Jumping)
			s.carryUntil = now + Movement.CarryTime
			pose(p, "SlideJump", 0.09, 0.34)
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
		pose(p, kind, duration * 0.47, duration)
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
			p:SetAttribute("DashStatus", Dash.label(s.dash, os.clock()))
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
		p:SetAttribute("EmptyReload", s.ammo == 0)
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
		if now < s.impulseUntil or not Dash.begin(s.dash, now, s.weapon == "Knife" and not s.stance) then
			return
		end
		stop(p, s, now)
		s.wallUntil = 0
		local dx, dz = Dash.horizontal(dir.X, dir.Z, r.CFrame.LookVector.X, r.CFrame.LookVector.Z)
		s.dashDirection = Vector3.new(dx, 0, dz)
		s.dashDistance = 0
		s.dashRoot = r
		if r:CanSetNetworkOwnership() then
			r:SetNetworkOwner(nil)
		end
		p:SetAttribute("DashStart", workspace:GetServerTimeNow())
		p:SetAttribute("DashStatus", "DASHING")
		local selected = s.cosmetics and s.cosmetics.equipped or Catalog.Defaults
		remote:FireAllClients("CosmeticFX", r.Position, selected.Dash)
		moveDash(p, s, r, c, Dash.TapDistance)
		return
	end
	if action == "WallJump" and s.wallNormal and now - s.lastWall < 0.16 and not s.jumped then
		s.jumped = true
		s.wallUntil = 0
		pose(p, "WallJump", 0.08, 0.32)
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
		if p:GetAttribute("CarryingUntil") or (p:GetAttribute("TrickUntil") or 0) > workspace:GetServerTimeNow() then
			spread *= 1.6
		end
		local frame = CFrame.lookAt(Vector3.zero, dir)
		local bloom = math.max(0, (s.bloom or 0) - (now - (s.lastShot or 0)) / g.Recovery * 4)
		s.bloom = math.min(4, bloom + 1)
		s.lastShot = now
		local connected, headshot = false, false
		local origin = r.Position + Vector3.new(0, 1.5, 0)
		local rays = {}
		s.trickShot = (p:GetAttribute("TrickUntil") or 0) > workspace:GetServerTimeNow()
		for i = 1, g.Pellets or 1 do
			local yaw = (math.random() - 0.5) * (spread * 2 + bloom * g.Horizontal)
			local pitch = (math.random() - 0.5) * spread * 2 + bloom * g.Vertical * 0.18
			local ray = (frame * CFrame.Angles(math.rad(pitch), math.rad(yaw), 0)).LookVector
			local v, hit = target(p, ray, math.max(85, g.Range * 2))
			if v then
				local accepted = damage(p, v, A.hit(g, hit.Distance, hit.Instance.Name))
				connected = accepted or connected
				headshot = headshot or (accepted and hit.Instance.Name == "Head")
			end
			table.insert(
				rays,
				{ position = hit and hit.Position or origin + ray * math.max(85, g.Range * 2), hit = hit ~= nil }
			)
		end
		s.trickShot = nil
		if mode.Training then
			s.shots = (s.shots or 0) + 1
			s.hits = (s.hits or 0) + (connected and 1 or 0)
			p:SetAttribute("Accuracy", math.round(s.hits * 100 / s.shots))
		end
		remote:FireClient(p, "Kick", g.Vertical, g.Horizontal)
		if connected then
			remote:FireClient(p, "HitConfirm", headshot)
		end
		rays[1].flash = g.Flash
		rays[1].conceal = g.Conceal
		remote:FireAllClients("Shot", origin, rays)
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
		pose(p, id, m.Startup, m.Startup + m.Window + m.Recovery)
		p:SetAttribute("Action", id)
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
		if b ~= "Z" and b ~= "X" and b ~= "V" then
			return
		end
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
		pose(p, s.power .. b, ability.Startup, ability.Startup + 0.22)
		beginStrike(p, s, c, ability.Guard, ability.Startup, false, function()
			s.recoveryUntil = os.clock() + 0.22
			powerRuntime.cast(p, b, dir, ability)
		end)
	end
end)
revival = Revival(Players, Run, function()
	return active and mode.Wins ~= nil
end, function(p)
	return participants[p] == true
end, function(a, v, pos)
	recordKill(a, v, pos)
end, function(p)
	local s = state(p)
	if s.dash and s.dash.started then
		endDash(p, s)
	end
	s.slide = nil
	s.wallUntil = 0
	s.carryUntil = 0
	s.pending = nil
	p:SetAttribute("Action", "")
	p:SetAttribute("TrickUntil", nil)
	s.wallStart = nil
	s.wallNormal = nil
	s.strike = nil
	s.recoveryUntil = math.max(s.recoveryUntil or 0, os.clock() + 0.2)
	stop(p, s, os.clock())
	setGuard(p, s, nil)
	p:SetAttribute("Sliding", false)
	p:SetAttribute("WallSide", 0)
end, function()
	return Config.CaptureEnabled ~= false and not (reservedMatch and reservedMatch.mode == "Ranked")
end)
Run.Heartbeat:Connect(function(dt)
	for p in pairs(participants) do
		local s = state(p)
		local h, r, c = body(p)
		local now = os.clock()
		if reservedMatch and reservedMatch.mode == "Ranked" and now >= (s.nextIdleSample or 0) then
			s.nextIdleSample = now + 1
			if
				not active
				or not h
				or p:GetAttribute("DownedUntil")
				or not s.idlePosition
				or (r.Position - s.idlePosition).Magnitude > 1
				or (s.lastShot or 0) > now - 2
				or s.guard ~= s.idleGuard
				or s.strike
			then
				s.idleSince = now
				if p:GetAttribute("RankedIdle") then
					p:SetAttribute("RankedIdle", false)
				end
			elseif now - (s.idleSince or now) >= 40 and not p:GetAttribute("RankedIdle") then
				p:SetAttribute("RankedIdle", true)
				remote:FireClient(p, "Notice", "Ranked inactivity detected")
			end
			if p:GetAttribute("RankedIdle") and active and h and not p:GetAttribute("DownedUntil") then
				s.warnedIdleSeconds = (s.warnedIdleSeconds or 0) + 1
				if s.warnedIdleSeconds >= 30 then
					conduct[tostring(p.UserId)] = "Idle"
				end
			end
			s.idlePosition = r and r.Position
			s.idleGuard = s.guard
		end
		if h then
			if s.power == "Glitch" and now >= (s.nextHistory or 0) then
				s.nextHistory = now + 0.1
				s.history = s.history or {}
				table.insert(s.history, { time = now, pos = r.Position })
				while #s.history > 1 and now - s.history[2].time >= 2 do
					table.remove(s.history, 1)
				end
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
			s.trickUsed = nil
			p:SetAttribute("TrickUntil", nil)
			s.wallStart = nil
			s.jumped = false
			s.wallNormal = nil
		end
		if s.dash and s.dash.started then
			if not active or not h or r ~= s.dashRoot or now < s.impulseUntil then
				endDash(p, s)
			else
				local elapsed = now - s.dash.started
				local remaining = Dash.distance(elapsed) - s.dashDistance
				if remaining > 0 then
					moveDash(p, s, r, c, remaining)
				end
				if s.dash.started and elapsed >= Dash.MaxHold then
					endDash(p, s)
				end
			end
		elseif s.dash then
			local label = Dash.label(s.dash, now)
			if label ~= s.dashLabel then
				s.dashLabel = label
				p:SetAttribute("DashStatus", label)
			end
		end
		local gear = s.weapon == "Gun" and not s.stance and s.stats or A.Knife
		if h then
			h.WalkSpeed = not active and 0
				or p:GetAttribute("DownedUntil") and (p:GetAttribute("CapturedBy") and 0 or 4)
				or p:GetAttribute("CarryingUntil") and 8
				or s.guard and 9
				or A.speed(
					gear,
					s.sprint,
					s.aim,
					gear.Model == "Gatehouse" and r and math.abs(r.CFrame.RightVector:Dot(h.MoveDirection)) or 0
				)
			if p:GetAttribute("DownedUntil") then
				h.Jump = false
			end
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
			if not active or not s.anchor or now < s.impulseUntil or s.dash.started or p:GetAttribute("CapturedBy") then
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
		local wallSide = 0
		if
			active
			and h
			and not s.pending
			and not s.strike
			and now >= math.max(s.brokenUntil, s.impulseUntil)
			and (s.wallUntil or 0) > os.clock()
			and not s.dash.started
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
					wallSide = hit.Normal:Dot(r.CFrame.RightVector) < 0 and 1 or -1
					s.wallNormal = hit.Normal
					s.lastWall = now
					r.AssemblyLinearVelocity = tangent.Unit * (30 - gear.Weight * 0.7) + Vector3.new(0, 2, 0)
				end
			end
		end
		if s.visualWall ~= wallSide then
			s.visualWall = wallSide
			p:SetAttribute("WallSide", wallSide)
		end
	end
end)
Players.PlayerRemoving:Connect(function(p)
	if reservedRoster and participants[p] then
		reconnectSlots[p.UserId] = {
			index = table.find(reservedRoster, p),
			team = p.Team,
			state = states[p],
			expires = os.clock() + (states[p].reconnectBudget or 120),
		}
	end
	cancelQueue(p)
	local members = table.clone((Parties.members(partyState, p)))
	Parties.leave(partyState, p)
	for _, member in members do
		if member ~= p then
			partyStatus(member)
		end
	end
	states[p] = nil
	queue[p] = nil
	participants[p] = nil
end)
status("Waiting for players")
local function train(p)
	p:SetAttribute("InTraining", true)
	p:SetAttribute("InLobby", false)
	participants = { [p] = true }
	spawn(p, blue, 1)
	local _, _, character = body(p)
	if not character then
		participants = {}
		if lobbyEnabled and p.Parent == Players then
			sendToLobby(p)
		end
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
	while p.Parent == Players and p:GetAttribute("InTraining") do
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
	participants = {}
	if lobbyEnabled and p.Parent == Players then
		sendToLobby(p)
		local h = body(p)
		if h then
			h.WalkSpeed = 16
		else
			pcall(function()
				p:LoadCharacterAsync()
			end)
			sendToLobby(p)
		end
	end
end

if transportRole == "Match" then
	local arrivals = {}
	local function admit(player)
		local id, match = transport.admit(player)
		if not id or (reservedId and id ~= reservedId) or (match.mode == "Ranked" and not Competitive.active()) then
			if not transport.returnLobby({ player }) then
				player:Kick("Reservation unavailable. Rejoin the lobby.")
			end
			return
		end
		reservedId, reservedMatch = id, match
		arrivals[player.UserId] = player
		if matchRunning then
			local slot = reconnectSlots[player.UserId]
			if not reservedRoster or not slot or os.clock() > slot.expires then
				transport.returnLobby({ player })
				return
			end
			reconnectSlots[player.UserId] = nil
			reservedRoster[slot.index] = player
			states[player] = slot.state
			slot.state.reconnectBudget = math.max(0, slot.expires - os.clock())
			player:SetAttribute("Power", slot.state.power)
			player:SetAttribute("Locked", slot.state.locked == true)
			participants[player] = true
			player.Team = slot.team
			player.Neutral = false
			player:SetAttribute("InLobby", false)
			player:SetAttribute("SpectateAllowed", true)
			player:SetAttribute("Eliminations", freeScores[tostring(player.UserId)] or 0)
			remote:FireClient(
				player,
				"Notice",
				(mode.Target or mode.Payload) and "Reconnected • waiting to respawn"
					or "Reconnected • deploying at the next round"
			)
		end
	end
	Players.PlayerAdded:Connect(admit)
	for _, p in Players:GetPlayers() do
		task.spawn(admit, p)
	end
	local deadline = os.clock() + 90
	while os.clock() < deadline do
		if reservedMatch then
			local ordered = {}
			for _, member in ipairs(reservedMatch.roster) do
				local p = arrivals[member.user]
				if p and p.Parent == Players then
					table.insert(ordered, p)
				end
			end
			local nextMode = Config.Modes[reservedMatch.mode == "Ranked" and "TeamElimination" or reservedMatch.mode]
			if nextMode and #ordered == #reservedMatch.roster and transport.claim(reservedId) then
				loadArena(nextMode)
				local renewing = true
				task.spawn(function()
					while renewing do
						task.wait(45)
						if renewing and not transport.claim(reservedId) then
							warn("Reserved roster lease renewal unavailable")
						end
					end
				end)
				runMatch(ordered)
				renewing = false
				return
			end
		end
		status("Waiting for reserved players")
		task.wait(1)
	end
	if reservedId then
		transport.finish(reservedId)
	end
	transport.returnLobby(Players:GetPlayers())
	return
end

if lobbyEnabled then
	root:SetAttribute("DistributedQueue", transportRole == "Lobby")
	root:SetAttribute("RankedQueue", transportRole == "Lobby" and Competitive.active())
	lobbySpawn, signs = Lobby.build(workspace, Config.Modes, function(p, id)
		if participants[p] or not p:GetAttribute("InLobby") then
			return
		end
		if id == "Locker" then
			remote:FireClient(p, "OpenCosmetics", "Locker")
		elseif id == "Shop" then
			remote:FireClient(p, "OpenCosmetics", "Shop")
		elseif Config.Modes[id] then
			local members = Parties.members(partyState, p)
			local requested = Config.Modes[id]
			if members[1] ~= p then
				remote:FireClient(p, "Notice", "Party leader controls the queue")
				return
			end
			if #members > (requested.Training and 1 or requested.Solo and 1 or requested.PerTeam) then
				remote:FireClient(p, "Notice", "Party is too large for this mode")
				return
			end
			for _, member in members do
				if member.Parent ~= Players or not member:GetAttribute("InLobby") or participants[member] then
					return
				end
			end
			local newMode = queue[p] ~= id and id or nil
			if transportRole == "Lobby" and not requested.Training then
				if queue[p] then
					if not transport.cancel(p) then
						return
					end
					for _, member in members do
						queue[member] = nil
						member:SetAttribute("QueuedMode", nil)
					end
				end
				if newMode and not transport.join(members, id) then
					remote:FireClient(p, "Notice", "Queue unavailable or already joined")
					return
				end
			elseif transportRole == "Lobby" and queue[p] and not transport.cancel(p) then
				return
			end
			for _, member in members do
				member:SetAttribute("AwaitRematch", false)
				queue[member] = newMode
				member:SetAttribute("QueuedMode", newMode)
			end
		end
	end)
	local arriveParty = transportRole == "Lobby"
		and require(root.RemoteParty)(remote, partyEligible, function(leader, p)
			if
				Parties.invite(partyState, leader, p, os.clock())
				and Parties.accept(partyState, p, os.clock(), partyEligible)
			then
				partyStatus(p)
				return true
			end
			return false
		end, releaseConfig.QueueNamespace)
	local function join(p)
		p.CharacterAdded:Connect(function()
			if not participants[p] then
				sendToLobby(p)
			end
		end)
		if p.Character then
			sendToLobby(p)
		else
			p:SetAttribute("LobbyRespawning", true)
			pcall(function()
				p:LoadCharacterAsync()
			end)
			p:SetAttribute("LobbyRespawning", false)
		end
		if arriveParty then
			arriveParty(p)
		end
	end
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	task.spawn(function()
		while true do
			if transportRole == "Lobby" then
				local modes = {}
				for name, data in pairs(Config.Modes) do
					if not data.Training then
						modes[name] = data.PerTeam
					end
				end
				if Competitive.active() then
					modes.Ranked = 4
				end
				transport.poll(modes)
				for p, id in pairs(queue) do
					if id ~= "Training" and not p:GetAttribute("QueuedMode") then
						queue[p] = nil
					end
				end
			end
			Lobby.refresh(signs, queue)
			for _, p in Players:GetPlayers() do
				if not participants[p] and not body(p) and not p:GetAttribute("LobbyRespawning") then
					p:SetAttribute("LobbyRespawning", true)
					task.spawn(function()
						pcall(function()
							p:LoadCharacterAsync()
						end)
						p:SetAttribute("LobbyRespawning", false)
					end)
				end
			end
			task.wait(1)
		end
	end)
	while true do
		local byMode = {}
		for p, id in pairs(queue) do
			if transportRole == "Lobby" and id ~= "Training" then
				continue
			end
			if p.Parent == Players and not p:GetAttribute("LobbyRespawning") and body(p) then
				byMode[id] = byMode[id] or {}
				table.insert(byMode[id], p)
			end
		end
		for _, id in Lobby.Order do
			local candidates = byMode[id]
			local nextMode = Config.Modes[id]
			if not candidates then
				continue
			end
			table.sort(candidates, function(a, b)
				return a.UserId < b.UserId
			end)
			local required = nextMode.Training and 1 or nextMode.PerTeam * 2
			if #candidates >= required then
				if not nextMode.Training then
					candidates = Parties.pick(partyState, candidates, nextMode.PerTeam)
					if not candidates then
						continue
					end
				end
				loadArena(nextMode)
				if nextMode.Training then
					local trainee = candidates[1]
					queue[trainee] = nil
					trainee:SetAttribute("QueuedMode", nil)
					train(trainee)
					status("Lobby")
				else
					runMatch(candidates)
				end
				break
			end
		end
		task.wait(1)
	end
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
