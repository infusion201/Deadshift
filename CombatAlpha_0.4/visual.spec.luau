local actor = { Pose = "Reload", PoseStartup = 0.4, PoseDuration = 1, MotionStart = 10 }
function actor:GetAttribute(k)
	return self[k]
end
local function sample(id, start, duration)
	actor.Pose, actor.PoseStartup, actor.PoseDuration = id, start, duration
	local _, _, wind, hit = Motion.sample(actor, 10 + start * 0.55)
	assert(wind > 0.999 and hit < 0.1, id)
	local _, _, _, strike = Motion.sample(actor, 10 + start)
	assert(strike > 0.999, id)
	assert(Motion.sample(actor, 10 + duration + 0.001) == "")
end
local function finite(joints)
	assert(joints.LeftShoulder and joints.RightShoulder)
	for _, angles in joints do
		for _, angle in angles do
			assert(math.abs(angle) < 360)
		end
	end
end
for id, m in Moves.List do
	sample(id, m.Startup, m.Startup + m.Window + m.Recovery)
	for i = 0, 40 do
		local _, u, wind, hit = Motion.sample(actor, 10 + i * actor.PoseDuration / 40)
		finite(BodyMotion.pose(id, u, wind, hit, m.Side, "", "Hands", 0))
	end
end
for power, definition in Powers.Definitions do
	for _, slot in { "Z", "X", "V" } do
		local key = power .. slot
		local m = definition[slot]
		assert(BodyMotion.Casts[key], key)
		sample(key, m.Startup, m.Startup + 0.22)
		finite(BodyMotion.pose(key, 0.5, 0, 1, "", "", "Knife", 0))
	end
end
for _, side in { "High", "Low", "Left", "Right" } do
	finite(BodyMotion.pose("", 0, 0, 0, "", side, "Gun", 0))
end
for i = 0, 100 do
	local reach, lower = Motion.reload(i / 100)
	assert(lower == 0 or reach == 1, "magazine moves without support")
end
actor.DashStart = 10
actor.DashStatus = "DASHING"
assert(Motion.dash(actor, 10) > 0 and Motion.dash(actor, 10.59) == 1)
actor.DashStatus = "DASH COOLDOWN"
assert(Motion.dash(actor, 10.02) > 0 and Motion.dash(actor, 10.2) == 0)
for _, id in A.Order do
	local data = MeshIndex[id]
	local groups = {}
	for _, row in data.Meshes do
		groups[row[1]] = true
	end
	for _, name in A.Slots do
		assert(groups[name], id .. " missing " .. name)
	end
	assert(data.RightGrip[3] == 0 and data.LeftGrip[3] < 0 and data.Sight[2] > 0)
end
for name, data in MeshIndex do
	if data.Pivot then
		local side = name:sub(-1)
		local root = name:sub(1, -2)
		assert(MeshIndex[root .. "L"] and MeshIndex[root .. "R"])
		assert(data[side == "R" and "RightGrip" or "LeftGrip"][3] == 0)
	end
end
print("Passed mesh mount, strike envelope, power pose, guard, reload contact and dash visual checks")
for sign = -1, 1, 2 do
	local _, flip = Motion.inspect(2, sign, 0.33, false)
	local _, _, spin = Motion.inspect(3, sign, 1, false)
	local _, _, reduced = Motion.inspect(3, sign, 0.42, true)
	assert(math.abs(flip) > 2.6 and spin == sign * math.pi * 2 and reduced == 0)
end

-- Check take sampling at endpoints, midpoint and outside an interrupted clip.
local function key(n)
	return {
		n = n,
		Lerp = function(a, b, t)
			return a.n + (b.n - a.n) * t
		end,
	}
end
local frames = { key(0), key(4), key(12) }
assert(Motion.frames(frames, -1) == 0 and Motion.frames(frames, 0.5) == 4)
assert(Motion.frames(frames, 0.75) == 8 and Motion.frames(frames, 2) == 12)
local previous = Settings.clean({ fov = 75, reduced = false })
assert(previous.touchLayout == "Right")
previous.touchLayout = "Raised"
assert(Settings.clean(previous).touchLayout == "Raised")
previous.touchLayout = "invalid"
assert(Settings.clean(previous) == nil)
print("Passed animation sample bounds and touch layout migration checks")
