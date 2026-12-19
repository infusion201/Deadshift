local speeds = { { 20, 27, 13 }, { 18, 24, 10 }, { 18, 25, 11 }, { 15, 20, 7 }, { 15.5, 21, 7.5 }, { 16.5, 22, 9 } }
for i, id in A.Order do
	local g = A.calculate(id, {})
	assert(
		A.speed(g, false, false) == speeds[i][1]
			and A.speed(g, true, false) == speeds[i][2]
			and A.speed(g, false, true) == speeds[i][3]
	)
	local example = {}
	for _, part in A.Examples[id] do
		example[A.Parts[part].Slot] = part
	end
	local build = assert(A.calculate(id, example))
	assert(build.Vertical >= 0.6 * g.Vertical and build.Sprint <= 1.12 * g.Sprint)
	assert(build.ADS >= 0.65 * g.ADS and build.Ready >= 0.65 * g.Ready and build.Reload >= 0.75 * g.Reload)
	assert(build.Range <= g.Range * 1.3 and build.Damage == g.Damage)
	for key, item in A.Parts do
		local result = A.calculate(id, { [item.Slot] = key })
		assert((result ~= nil) == (not item.Allowed or item.Allowed[id] == true))
	end
end
assert(A.Knife.Run == 22 and A.Knife.Sprint == 30)
assert(not A.calculate("Wasp", { Grip = "Mini" }))
assert(not A.calculate("Wasp", { Optic = "Fake" }))
assert(not A.calculate("Wasp", { Skin = "Quickdraw" }))
assert(not A.calculate("Wasp", {
	Optic = "Mini",
	Muzzle = "Brake",
	Barrel = "Short",
	Underbarrel = "Angled",
	Grip = "Sprint",
	Stock = "Mobile",
}))
local ar = A.calculate("Raptor", { Grip = "Quickdraw", Barrel = "Short", Muzzle = "Compensator" })
assert(math.abs(ar.ADS - 0.205) < 1e-6)
assert(A.calculate("Raptor", { Magazine = "Fast" }).Magazine == 26)
assert(A.hit(A.Guns.Longshot, 1, "Head") < 100)
assert(A.hit(A.Guns.Breach, 1, "Torso") * 8 == 64)
assert(A.hit(ar, 200, "Torso") < 18)
local seen = {}
for _, axis in { "", "A", "W", "S", "D" } do
	for _, right in { true, false } do
		for _, air in { true, false } do
			local id = Moves.select(false, axis, right, air)
			assert(Moves.List[id].Range > 0)
			seen[id] = true
		end
	end
end
local n = 0
for _ in seen do
	n += 1
end
assert(n == 10 and Moves.scale(0) == 1 and Moves.scale(15) == 0.55)
for _, side in { "Left", "Right", "High", "Low" } do
	assert(Moves.block(side, side, 1, 0.15) == 0)
	assert(Moves.block(side, side, 1, 0.16) == 0.2)
	assert(Moves.block(side, side, -1, 0.1) == 1)
	assert(Moves.block(side, nil, 1, 0.1) == 1)
end
assert(Moves.block("Left", "Right", 1, 0.05) == 1)
print("Passed class, attachment, damage, move and guard rules")

-- Run the actual server event and heartbeat handlers with fake Roblox boundaries.
local t = 100
local os = {
	clock = function()
		return t
	end,
}
local workspace = { GetServerTimeNow = os.clock }
local extinction = {}
local Models = { equip = function() end }
local taskQueue
local task = {
	delay = function(delay, finish)
		taskQueue = { t + delay, finish }
	end,
}
local function advance(dt)
	t += dt
	if taskQueue and t >= taskQueue[1] then
		local job = taskQueue
		taskQueue = nil
		job[2]()
	end
end
local function signal()
	return {
		Connect = function(self, f)
			self.fire = f
		end,
	}
end
local Run = { Heartbeat = signal() }
local remote = { OnServerEvent = signal(), FireClient = function() end }
local mode = Config.Modes.Duel
local Enum = { Material = { Air = "air" } }
local function player(x)
	local h = {
		Health = 100,
		TakeDamage = function(self, d)
			self.Health -= d
		end,
	}
	local r = {
		Position = setmetatable({ x = x }, {
			__sub = function(a, b)
				return { Unit = a.x - b.x }
			end,
		}),
		CFrame = { LookVector = {
			Dot = function(_, u)
				return u
			end,
		} },
	}
	local c = {
		FindFirstChildOfClass = function()
			return h
		end,
		FindFirstChild = function()
			return r
		end,
	}
	return {
		Character = c,
		IsA = function()
			return false
		end,
		GetAttribute = function(self, k)
			return self[k]
		end,
		SetAttribute = function(self, k, v)
			self[k] = v
		end,
	}
end
local aim = { X = 1, Y = 0, Z = 0, Magnitude = 1, Unit = vector.create(1, 0, 0) }
local builtinType = typeof
local function typeof(value)
	return value == aim and "Vector3" or builtinType(value)
end
local profiles = {
	saveSlot = function(_, user, weapon, build, callback)
		callback(false)
	end,
}
local root =
	{ PowerRuntime = "runtime", Cosmetics = "cosmetics", CosmeticStore = "store", EliminationEffects = "eliminations" }
local powerRuntime
local function require(name)
	if name == "cosmetics" then
		return Cosmetics
	end
	if name == "eliminations" then
		return EliminationEffects
	end
	if name == "store" then
		return {
			new = function()
				return {}
			end,
		}
	end
	return function(api)
		return { cast = function() end }
	end
end
local Catalog = Cosmetics
local Elimination = EliminationEffects
local cosmetics = {}
-- Revival runtime is exercised with its own Roblox boundary simulation.
local Revival = function()
	return {
		hit = function()
			return false
		end,
		reset = function() end,
		cancel = function() end,
		action = function() end,
		finalize = function() end,
	}
end
-- SERVER
local p, v = player(1), player(0)
local send = remote.OnServerEvent.fire
local function build(id, parts)
	send(p, "Build", id, { name = "test", parts = parts, slot = 1 })
end
state(p).locked = true
build("Atlas", { Optic = "8x" })
assert(state(p).gun == "Raptor")
advance(0.3)
build("Atlas", { Magazine = "Extended" })
assert(state(p).gun == "Atlas")
participants[p], participants[v], active = true, true, true
reset(p)
reset(v)
local s = state(p)
local g = s.stats
build("Wasp", {})
assert(s.gun == "Atlas")
send(p, "Equip", "Gun")
send(p, "Equip", "Knife")
advance(g.Equip + A.Knife.Holster - 0.01)
assert(s.weapon == "Knife" and s.pending)
advance(0.02)
assert(s.weapon == "Gun")
send(p, "Sprint", true)
Run.Heartbeat.fire(0.01)
assert(body(p).WalkSpeed == g.Sprint)
send(p, "Sprint", false)
assert(s.readyAt == t + g.Ready)
send(p, "ADS", true)
assert(s.aim == t + g.ADS)
Run.Heartbeat.fire(0.01)
assert(body(p).WalkSpeed == g.Strafe)
s.ammo = 0
local reserve = s.reserve
send(p, "Reload")
send(p, "Equip", "Knife")
advance(g.Empty - 0.01)
assert(s.ammo == 0 and s.pending)
advance(0.02)
assert(s.ammo == g.Magazine and s.ammo + s.reserve == reserve and s.weapon == "Gun")
beginStrike(p, s, p.Character, "High", 0.3, true, function()
	error("Feinted attack resolved")
end)
s.cd.Melee = t + 0.6
send(p, "Feint")
assert(not s.strike and s.cd.Melee == t + 0.6)
advance(0.4)
send(v, "Guard", "Left")
damage(p, v, 10, "Left")
assert(body(v).Health == 100 and s.recoveryUntil > t)
advance(0.2)
damage(p, v, 10, "Left")
assert(body(v).Health == 98)
guardMeter(v, state(v), 1)
damage(p, v, 10, "Left")
assert(state(v).brokenUntil == t + 0.8 and not state(v).guard)
advance(0.81)
Run.Heartbeat.fire(0.01)
assert(state(v).guardMeter == 35)
advance(2)
Run.Heartbeat.fire(0.5)
assert(state(v).guardMeter == 47)
print("Passed server build, swap, sprint, ADS, reload, feint and guard simulation")

target = function()
	return nil
end
for _, key in { "Z", "X", "V" } do
	send(p, "Power", aim, key)
	assert(s.strike and p[key .. "Until"] == t + Config.Powers.Vector[key].Cooldown)
	advance(0.7)
	advance(0.23)
	send(p, "Power", aim, key)
	assert(not s.strike)
end
send(p, "Power", aim, "bad")
assert(not s.strike)
print("Passed Vector input, startup and cooldown checks")
send(p, "Stance")
advance(1)
assert(s.stance)
local cases = {
	{ "", false, false, "Punch" },
	{ "", true, false, "Kick" },
	{ "W", false, false, "Heavy" },
	{ "W", true, false, "Roundhouse" },
	{ "S", false, false, "Retreat" },
	{ "S", true, false, "Backflip" },
	{ "A", false, false, "LeftHook" },
	{ "D", false, false, "RightHook" },
	{ "", false, true, "Uppercut" },
	{ "", true, true, "Spin" },
}
for _, case in cases do
	body(p).FloorMaterial = case[3] and Enum.Material.Air or "floor"
	send(p, "Melee", aim, { axis = case[1], secondary = case[2] })
	assert(s.strike and p.Action == case[4], case[4])
	local untilTime = s.cd.Melee
	send(p, "Feint")
	assert(not s.strike and s.cd.Melee == untilTime)
	advance(1.3)
end
print("Passed all ten manual startup and feint paths")

-- Actual end/release/reset and equipment transitions cannot shorten cooldown.
body(p).FloorMaterial = "floor"
send(p, "Equip", "Knife")
advance(2)
assert(s.weapon == "Knife" and not s.stance)
assert(Dash.begin(s.dash, t, true))
send(p, "DashRelease")
local deadline = s.dash.readyAt
assert(deadline == t + 1 and not s.dash.started)
send(p, "DashRelease")
assert(s.dash.readyAt == deadline)
reset(p)
assert(s.dash.readyAt == deadline)
assert(not Dash.begin(s.dash, t + 0.999, true))
advance(1)
assert(Dash.begin(s.dash, t, true))
reset(p) -- interruption starts a new cooldown, never grants readiness
assert(s.dash.readyAt == t + 1 and not s.dash.started)
local swapDeadline = s.dash.readyAt
send(p, "Equip", "Gun")
advance(2)
assert(s.weapon == "Gun" and s.dash.readyAt == swapDeadline)
send(p, "Equip", "Knife")
advance(2)
assert(s.weapon == "Knife" and s.dash.readyAt == swapDeadline)
assert(Dash.begin(s.dash, t, true))
send(p, "DashRelease")
print("Passed end-based dash cooldown, repeated knife dashes, release replay, swap and respawn preservation")

local effects = 0
remote.FireAllClients = function(_, kind, position, id)
	if kind == "CosmeticFX" then
		assert(id == "ko1")
		effects += 1
	end
end
reset(p)
reset(v)
p.Team = "Blue"
v.Team = "Red"
damage(p, v, 100)
damage(p, v, 100)
assert(effects == 1 and state(p).streak == 1 and state(v).eliminated)
print("Passed actual server damage elimination and duplicate-hit path")

assert(not Extinction.activate({}, 1, 19, 0))
local match = {}
assert(Extinction.activate(match, 1, 20, 10))
assert(not Extinction.activate(match, 2, 50, 11))
assert(not Extinction.due(match, 14.99) and Extinction.due(match, 15))
assert(not Extinction.eligible(Config.Modes.TeamElimination, false))
assert(not Extinction.eligible(Config.Modes.TeamDeathmatch, true))
assert(Extinction.eligible(Config.Modes.TeamDeathmatch12, false))
print("Passed EXTINCTION threshold, single activation, warning duration and mode gates")

assert(Extinction.resolve(match, 15))
assert(not Extinction.resolve(match, 15))
assert(not Extinction.resolve(match, 99))
print("Passed single EXTINCTION resolution")

-- Actual action handler: aerial activation is manual and never changes dash state.
reset(p)
local ph = p.Character:FindFirstChildOfClass("Humanoid")
ph.Health = 100
ph.FloorMaterial = Enum.Material.Air
state(p).weapon = "Gun"
state(p).dash.readyAt = t + 10
send(p, "TrickShot")
local trick = p:GetAttribute("TrickUntil")
assert(trick and state(p).trickUsed and state(p).dash.readyAt > t)
advance(1)
send(p, "TrickShot")
assert(p:GetAttribute("TrickUntil") == trick and state(p).dash.readyAt > t)
state(p).trickUsed = nil
state(p).guard = "High"
send(p, "TrickShot")
assert(p:GetAttribute("TrickUntil") == trick)
state(p).guard = nil
ph.FloorMaterial = "Ground"
send(p, "TrickShot")
assert(p:GetAttribute("TrickUntil") == trick)
p:SetAttribute("DownedUntil", t + 15)
send(p, "Equip", "Knife")
assert(not state(p).pending)
send(p, "Power", "Z", aim)
assert(not state(p).pending)
p:SetAttribute("DownedUntil", nil)
assert(not Config.SecondChance.Enabled and not Config.SecondChance.StudioPreview and Config.SecondChance.ProductId == 0)
assert(Config.Modes.CasualSecondChance.SecondChance and not Config.Modes.TeamElimination.SecondChance)
print("Passed actual aerial action, once-per-jump, guard/ground/downed gates and disabled Second Chance configuration")
-- Server-confirmed assistance pings cannot be spammed or sent while standing.
local help = 0
local notifications = 0
remote.FireClient = function(_, recipient, kind, message)
	if kind == "ReviveHelp" then
		help += 1
	end
	if kind == "Streak" and message == "AERIAL SHIFT" then
		notifications += 1
	end
end
reset(p)
reset(v)
body(p).Health = 100
v.Character:FindFirstChildOfClass("Humanoid").Health = 100
p.Team = "Blue"
v.Team = "Blue"
send(p, "RequestHelp")
assert(help == 0)
p:SetAttribute("DownedUntil", t + 15)
send(p, "RequestHelp")
send(p, "RequestHelp")
assert(help == 1)
advance(5)
send(p, "RequestHelp")
assert(help == 2)
p:SetAttribute("DownedUntil", nil)
v.Team = "Red"
state(p).trickShot = true
recordKill(p, v, {})
recordKill(p, v, {})
assert(notifications == 1)
state(p).trickShot = nil
assert(Config.CaptureKey ~= "B" and Config.CaptureKey ~= Config.FeintKey)
print("Passed actual help ping gates, duplicate aerial elimination announcement and nonconflicting keys")
