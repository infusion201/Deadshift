local M = {}
local function move(side, damage, startup, recovery, reach, push, air)
	return {
		Side = side,
		Damage = damage,
		Startup = startup,
		Recovery = recovery,
		Range = reach,
		Push = push,
		Air = air,
		Window = 0.09,
	}
end
M.List = {
	Punch = move("Left", 5, 0.19, 0.14, 6, 3),
	Kick = move("Right", 7, 0.24, 0.2, 6.5, 7),
	Heavy = move("High", 10, 0.35, 0.28, 6, 10),
	Roundhouse = move("High", 9, 0.31, 0.26, 7, 11),
	Retreat = move("Low", 6, 0.23, 0.18, 6, 6),
	Backflip = move("Low", 9, 0.32, 0.26, 6.5, 13),
	LeftHook = move("Left", 8, 0.25, 0.21, 6, 8),
	RightHook = move("Right", 8, 0.25, 0.21, 6, 8),
	Uppercut = move("High", 7, 0.23, 0.19, 6, 5, true),
	Spin = move("Right", 8, 0.26, 0.22, 7, 12, true),
	Slash = move("Left", 25, 0.25, 0.32, 6, 6),
	Reverse = move("Right", 25, 0.25, 0.32, 6, 6),
	Cross = move("High", 32, 0.39, 0.42, 6.5, 9),
	Sweep = move("Low", 28, 0.35, 0.36, 6.5, 8),
}
function M.select(knife, axis, secondary, air)
	if knife then
		if air or axis == "W" then
			return "Cross"
		end
		if axis == "S" then
			return "Sweep"
		end
		return secondary and "Reverse" or "Slash"
	end
	if air then
		return secondary and "Spin" or "Uppercut"
	end
	if axis == "W" then
		return secondary and "Roundhouse" or "Heavy"
	end
	if axis == "S" then
		return secondary and "Backflip" or "Retreat"
	end
	if not secondary and axis == "A" then
		return "LeftHook"
	end
	if not secondary and axis == "D" then
		return "RightHook"
	end
	return secondary and "Kick" or "Punch"
end
function M.block(guard, side, facing, elapsed)
	if not side or guard ~= side or facing <= 0.15 then
		return 1
	end
	return elapsed <= 0.15 and 0 or 0.2
end
function M.scale(count)
	return math.max(0.55, 1 - 0.08 * count)
end
return M
