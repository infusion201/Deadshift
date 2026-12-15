local Movement = {
	Duration = 0.64,
	Cooldown = 1.1,
	CarryTime = 0.32,
}

function Movement.slideSpeed(sprint, elapsed)
	local start = math.min(34, sprint * 1.14)
	local finish = sprint * 0.54
	return start + (finish - start) * math.clamp(elapsed / Movement.Duration, 0, 1)
end

function Movement.canSlide(sprinting, grounded, speed, sprint)
	return sprinting and grounded and speed >= sprint * 0.6 and speed <= sprint * 1.22
end

function Movement.jumpCarry(sprint, current)
	return math.min(sprint * 1.08, current)
end

return Movement
