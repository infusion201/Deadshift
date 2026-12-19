local Dash = {
	TapDistance = 8,
	MaxDistance = 24,
	MaxHold = 0.6,
	Cooldown = 1,
}

-- Normalize only horizontal components, including a tilted-avatar fallback.
function Dash.horizontal(x, z, fx, fz)
	local magnitude = math.sqrt(x * x + z * z)
	if magnitude < 0.01 then
		x, z = fx, fz
		magnitude = math.sqrt(x * x + z * z)
	end
	if magnitude ~= magnitude or magnitude < 0.01 or magnitude == math.huge then
		return 0, -1
	end
	return x / magnitude, z / magnitude
end

function Dash.state()
	return { readyAt = 0 }
end

function Dash.remaining(state, now)
	return math.max(0, state.readyAt - now)
end

function Dash.begin(state, now, knives)
	if state.started or now < state.readyAt or not knives then
		return false
	end
	state.started = now
	return true
end

-- Only a real end starts the cooldown. Duplicate release messages cannot move it.
function Dash.finish(state, now)
	if not state.started then
		return false
	end
	state.started = nil
	state.readyAt = now + Dash.Cooldown
	return true
end

function Dash.distance(elapsed)
	return Dash.TapDistance + (Dash.MaxDistance - Dash.TapDistance) * math.clamp(elapsed / Dash.MaxHold, 0, 1)
end

function Dash.sweptDistance(requested, obstacle)
	if obstacle == nil then
		return requested
	end
	return math.clamp(obstacle - 0.25, 0, requested)
end

function Dash.label(state, now)
	if state.started then
		return "DASHING"
	end
	if Dash.remaining(state, now) > 0 then
		return "DASH COOLDOWN"
	end
	return "DASH READY"
end

return Dash
