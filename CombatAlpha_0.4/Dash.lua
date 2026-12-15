local Dash = {
	TapDistance = 8,
	MaxDistance = 24,
	MaxHold = 0.6,
	GunHold = 0.5,
}

function Dash.state()
	return { available = true }
end

function Dash.begin(state, now, knives)
	if not state.available or not knives then
		return false
	end
	state.available = false
	state.started = now
	state.gunSince = nil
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

function Dash.holster(state, now)
	local qualified = state.gunSince ~= nil and now - state.gunSince >= Dash.GunHold
	state.gunSince = nil
	return qualified
end

function Dash.equip(state, weapon, now, qualified)
	if weapon == "Gun" then
		state.gunSince = now
	elseif weapon == "Knife" and qualified then
		state.available = true
	end
end

function Dash.label(state, now)
	if state.started then
		return "DASHING"
	end
	if state.available then
		return "DASH READY"
	end
	if not state.gunSince then
		return "EQUIP GUN"
	end
	if now - state.gunSince < Dash.GunHold then
		return "RECHARGING"
	end
	return "EQUIP KNIVES"
end

return Dash
