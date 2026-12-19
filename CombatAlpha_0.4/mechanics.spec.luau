-- Actual Revival runtime, with only Roblox services/geometry replaced.
local now = 0
local function signal()
	local callbacks = {}
	return {
		Connect = function(_, f)
			table.insert(callbacks, f)
		end,
		fire = function(_, ...)
			for _, f in callbacks do
				f(...)
			end
		end,
	}
end
local mt = {}
local function vec(x)
	return setmetatable({ x = x, Magnitude = math.abs(x) }, mt)
end
mt.__sub = function(a, b)
	return vec(a.x - b.x)
end
mt.__mul = function(a, b)
	return vec(a.x * b)
end
local CFrame = {
	new = function()
		return {}
	end,
}
local Vector3 = {
	zero = vec(0),
	new = function(x)
		return vec(x)
	end,
}
local RaycastParams = {
	new = function()
		return {}
	end,
}
local Enum = { RaycastFilterType = { Exclude = 1 }, KeyCode = { E = 1 } }
local blocked = false
local workspace = {
	GetServerTimeNow = function()
		return now
	end,
	Raycast = function()
		return blocked and {} or nil
	end,
}
workspace.Blockcast = workspace.Raycast
local prompts = {}
local Instance = {
	new = function(kind)
		assert(kind == "ProximityPrompt")
		local p = {
			PromptButtonHoldBegan = signal(),
			PromptButtonHoldEnded = signal(),
			Destroy = function(self)
				self.destroyed = true
			end,
		}
		table.insert(prompts, p)
		return p
	end,
}
local players = { PlayerRemoving = signal() }
local run = { Heartbeat = signal() }
local roster = {}
local function player(id, team)
	local h = { Health = 100 }
	local cf = setmetatable({ LookVector = vec(1) }, {
		__mul = function(a)
			return a
		end,
	})
	local r = {
		Position = vec(id),
		CFrame = cf,
		CanSetNetworkOwnership = function()
			return true
		end,
		SetNetworkOwner = function() end,
		SetNetworkOwnershipAuto = function() end,
	}
	local p = { UserId = id, DisplayName = tostring(id), Team = team, Parent = true }
	function p:SetAttribute(k, v)
		self[k] = v
	end
	function p:GetAttribute(k)
		return self[k]
	end
	p.Character = {
		FindFirstChildOfClass = function()
			return h
		end,
		FindFirstChild = function()
			return r
		end,
	}
	roster[p] = true
	return p, h, r
end
-- RUNTIME
local active = true
local credits = 0
local disabled = 0
local runtime = Runtime(players, run, function()
	return active
end, function(p)
	return roster[p]
end, function()
	credits += 1
end, function()
	disabled += 1
end, function()
	return true
end)
local enemy = player(1, "Red")
local victim, h = player(2, "Blue")
local ally = player(3, "Blue")
local function tick(t)
	now = t
	run.Heartbeat:fire()
end
assert(runtime.hit(enemy, victim, 100) and h.Health == 1 and victim.DownedUntil == 15 and credits == 0)
assert(disabled == 1)
local prompt = prompts[#prompts]
prompt.PromptButtonHoldBegan:fire(enemy)
assert(not enemy.RevivingUntil)
prompt.PromptButtonHoldBegan:fire(ally)
tick(2.99)
assert(h.Health == 1 and credits == 0)
tick(3)
assert(h.Health == 40 and not victim.DownedUntil and victim.RevivedThisRound)
assert(runtime.hit(enemy, victim, 40))
prompts[#prompts].PromptButtonHoldBegan:fire(ally)
tick(6)
assert(h.Health == 1 and not ally.RevivingUntil)
tick(18)
assert(h.Health == 0 and credits == 1)
tick(19)
assert(credits == 1)
runtime.reset(victim)
h.Health = 100
assert(runtime.hit(enemy, victim, 100))
local p2 = prompts[#prompts]
p2.PromptButtonHoldBegan:fire(ally)
tick(20)
p2.PromptButtonHoldEnded:fire(ally)
tick(23)
assert(h.Health == 1)
p2.PromptButtonHoldBegan:fire(ally)
blocked = true
tick(24)
blocked = false
assert(not ally.RevivingUntil)
runtime.action(enemy, "Capture")
assert(victim.CapturedBy == enemy.UserId and enemy.CarryingUntil == 28)
runtime.action(victim, "EscapeCapture")
runtime.action(victim, "EscapeCapture") -- spam cannot accelerate escape
assert(victim.CapturedBy)
tick(24.36)
runtime.action(victim, "EscapeCapture")
tick(24.72)
runtime.action(victim, "EscapeCapture")
assert(not victim.CapturedBy and not enemy.CarryingUntil)
runtime.action(enemy, "Capture")
assert(not victim.CapturedBy)
assert(runtime.hit(enemy, victim, 1) and credits == 2 and h.Health == 0)
runtime.reset(victim)
h.Health = 100
runtime.hit(enemy, victim, 100)
runtime.action(enemy, "Capture")
tick(28.73)
assert(not victim.CapturedBy)
runtime.finalize()
assert(credits == 3)
runtime.finalize()
assert(credits == 3)
runtime.reset(victim)
h.Health = 100
runtime.hit(enemy, victim, 100)
runtime.action(enemy, "Capture")
runtime.hit(ally, enemy, 1)
assert(not victim.CapturedBy) -- rescue
players.PlayerRemoving:fire(victim)
assert(credits == 4)
runtime.reset(victim)
h.Health = 100
runtime.hit(enemy, victim, 100)
active = false
tick(29)
assert(not victim.DownedUntil and credits == 4)
print(
	"Passed actual down/revive/capture runtime: timing, interruption, LOS, once-per-round, escape rate, rescue, bleedout, finish, disconnect and cleanup"
)
