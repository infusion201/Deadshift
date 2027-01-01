-- Client-only pose clock. Startup ends at contact, then ease back through recovery.
local Motion = {}
function Motion.ease(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
function Motion.sample(p, now)
	local id = p:GetAttribute("Pose") or ""
	local start = p:GetAttribute("PoseStartup") or 0.1
	local duration = p:GetAttribute("PoseDuration") or 0.2
	local age = now - (p:GetAttribute("MotionStart") or 0)
	if age < 0 or age >= duration or id == "" then
		return "", 0, 0, 0
	end
	local progress = age / duration
	local wind = Motion.ease(age / (start * 0.55)) * (1 - Motion.ease((age / start - 0.55) / 0.45))
	local strike = Motion.ease((age / start - 0.47) / 0.53) * (1 - Motion.ease((age - start) / (duration - start)))
	return id, progress, wind, strike
end
function Motion.reload(progress)
	-- Take the magazine, lower and seat it, then release.
	local reach = Motion.ease(progress / 0.22) * (1 - Motion.ease((progress - 0.78) / 0.22))
	local lower = Motion.ease((progress - 0.23) / 0.24) * (1 - Motion.ease((progress - 0.56) / 0.2))
	return reach, lower
end
function Motion.dash(p, now)
	local age = now - (p:GetAttribute("DashStart") or -1)
	if age < 0 then
		return 0
	end
	-- Keep a short follow-through even if press and release replicate together.
	if p:GetAttribute("DashStatus") == "DASHING" then
		return 0.72 + 0.28 * Motion.ease(age / 0.35)
	end
	return 0.72 * (1 - Motion.ease(age / 0.17))
end
function Motion.inspect(shape, sign, u, reduced)
	local amount = reduced and 0.2 or 1
	local phase = Motion.ease(u)
	if shape == 2 then
		return sign * 0.67 * math.sin(4 * math.pi * phase) * amount,
			sign * 2.79 * math.sin(2 * math.pi * phase) * amount,
			0
	elseif shape == 3 and not reduced then
		return 0, 0, sign * math.pi * 2 * phase
	end
	return 0, 0, 0
end
function Motion.frames(frames, progress)
	local sample = math.clamp(progress, 0, 1) * (#frames - 1)
	local index = math.min(math.floor(sample) + 1, #frames - 1)
	return frames[index]:Lerp(frames[index + 1], sample - index + 1)
end
return Motion
