-- Headless runtime harness. Raycasts, characters, physics and time are fakes.
local V = {}
local mt = {}
function V.new(x, y, z)
	return setmetatable({ X = x, Y = y, Z = z }, mt)
end
mt.__add = function(a, b)
	return V.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
mt.__sub = function(a, b)
	return V.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
mt.__mul = function(a, b)
	return V.new(a.X * b, a.Y * b, a.Z * b)
end
mt.__unm = function(a)
	return a * -1
end
mt.__index = function(v, k)
	local n = math.sqrt(v.X ^ 2 + v.Y ^ 2 + v.Z ^ 2)
	if k == "Magnitude" then
		return n
	end
	if k == "Unit" then
		assert(n > 0)
		return v * (1 / n)
	end
end
V.zero = V.new(0, 0, 0)
V.yAxis = V.new(0, 1, 0)
local Vector3 = V
local dir = V.new(1, 0, 0)
local clock = 10
local os = {
	clock = function()
		return clock
	end,
}
local delays = {}
local task = {
	delay = function(_, fn)
		table.insert(delays, fn)
	end,
	wait = function() end,
}
local p = {
	GetAttribute = function()
		return false
	end,
}
local victim = { SetAttribute = function() end }
local r = { Position = V.zero, CFrame = { LookVector = dir, RightVector = V.new(0, 0, 1) } }
local vr = { Position = dir * 5 }
local c = {
	GetPivot = function()
		return r.Position
	end,
	PivotTo = function(_, v)
		r.Position = v
	end,
}
p.Character = c
local visible, ready = true, true
local wall = {
	IsDescendantOf = function()
		return false
	end,
}
local workspace = {
	Raycast = function(_, origin, vector)
		if origin == r.Position then
			return { Position = vr.Position }
		end
		if not visible then
			return { Instance = wall }
		end
	end,
	Blockcast = function()
		return nil
	end,
}
-- RUNTIME
local state, enemy = {}, {}
local hits, amount, force = 0, 0, nil
local api = {
	ready = function()
		return ready
	end,
	body = function(player)
		return {}, player == p and r or vr, player == p and c or victim
	end,
	bodyCharacter = function(player)
		return player == p and c or victim
	end,
	enemies = function()
		return { victim }
	end,
	state = function(player)
		return player == p and state or enemy
	end,
	params = function() end,
	target = function()
		return visible and victim
	end,
	remote = { FireAllClients = function() end },
	damage = function(_, _, d, _, impulse)
		hits += 1
		amount += d
		force = impulse
		return true
	end,
}
local rt = runtime(api)
local function cast(style, slot)
	state.power = style
	rt.cast(p, slot, dir, Powers.Definitions[style][slot])
	for _, fn in delays do
		fn()
	end
	table.clear(delays)
end
for _, style in Powers.Order do
	for _, slot in { "Z", "X", "V" } do
		local def = Powers.Definitions[style][slot]
		state = { power = style, energy = 4, echo = { pos = vr.Position, time = clock }, history = {
			{ pos = dir * 2, time = clock - 2 },
		} }
		r.Position = V.zero
		hits, amount = 0, 0
		cast(style, slot)
		if def.Kind == "Charge" then
			assert(state.charge and hits == 0)
			cast(style, slot)
			assert(not state.charge)
		end
		if def.Kind == "Step" or def.Kind == "Rewind" then
			assert(r.Position.Magnitude > 0 and hits == 0)
		elseif def.Kind == "Deflect" then
			assert(state.deflectUntil > clock and hits == 0)
		else
			assert(hits > 0, style .. slot)
			assert(amount == def.Damage + (def.Kind == "Heat" and 4 or 0), style .. slot)
		end
		if def.Kind == "Launch" then
			assert(force.Y > 0)
		end
		if def.Kind == "Interrupt" then
			assert(enemy.recoveryUntil > clock)
		end
	end
end
state.power = "Voltage"
hits = 0
rt.cast(p, "V", dir, Powers.Definitions.Voltage.V)
ready = false
for _, fn in delays do
	fn()
end
assert(hits == 0)
print("Passed 24 active power runtime paths and post-death delayed strike cancellation with simulated physics")
