local P = {}
P.Order = { "Vector", "Voltage", "Rupture", "Singularity", "Sever", "Inferno", "Glitch", "Resonance" }
local function ability(name, kind, damage, range, side, start)
	return { Name = name, Kind = kind, Damage = damage, Range = range, Guard = side, Startup = start or 0.28 }
end
P.Definitions = {
	Vector = {
		Color = { 55, 175, 255 },
		Role = "Momentum control",
		Z = ability("Ascension", "Launch", 8, 18, "High", 0.22),
		X = ability("Attraction", "Pull", 0, 32, "High"),
		V = ability("Repulsion", "Push", 10, 18, "Right", 0.24),
	},
	Voltage = {
		Color = { 255, 235, 65 },
		Role = "Precision tempo",
		Z = ability("Flash Step", "Step", 0, 12, "High", 0.16),
		X = ability("Lightning Grasp", "Interrupt", 10, 12, "Left", 0.24),
		V = ability("Thunderbolt", "Bolt", 18, 80, "High", 0.42),
	},
	Rupture = {
		Color = { 255, 85, 30 },
		Role = "Area pressure",
		Z = ability("Blast Uppercut", "Launch", 12, 10, "High", 0.36),
		X = ability("Detonation", "Charge", 15, 24, "Low", 0.4),
		V = ability("Meteor Impact", "Area", 20, 26, "High", 0.7),
	},
	Singularity = {
		Color = { 155, 70, 230 },
		Role = "Battlefield control",
		Z = ability("Gravity Well", "Well", 0, 28, "Low", 0.4),
		X = ability("Zero Gravity", "Float", 0, 24, "High", 0.45),
		V = ability("Collapse", "Collapse", 18, 28, "High", 0.65),
	},
	Sever = {
		Color = { 80, 245, 210 },
		Role = "Blade precision",
		Z = ability("Phantom Cut", "Bolt", 12, 45, "Left", 0.32),
		X = ability("Blade Deflection", "Deflect", 0, 0, "High", 0.12),
		V = ability("Execution Cross", "Strike", 20, 10, "Right", 0.42),
	},
	Inferno = {
		Color = { 255, 165, 35 },
		Role = "Varied pressure",
		Z = ability("Dragon Kick", "Launch", 12, 11, "High", 0.3),
		X = ability("Flame Jet", "Step", 0, 10, "Low", 0.22),
		V = ability("Solar Burst", "Heat", 18, 22, "High", 0.45),
	},
	Glitch = {
		Color = { 245, 65, 230 },
		Role = "Repositioning",
		Z = ability("Blink", "Step", 0, 10, "High", 0.2),
		X = ability("Displace", "Side", 8, 14, "Right", 0.3),
		V = ability("Rewind", "Rewind", 0, 32, "High", 0.32),
	},
	Resonance = {
		Color = { 175, 225, 255 },
		Role = "Rhythm and prediction",
		Z = ability("Sonic Palm", "Push", 10, 20, "Right", 0.3),
		X = ability("Echo", "Echo", 8, 24, "Low", 0.55),
		V = ability("Frequency Break", "Heat", 18, 26, "High", 0.44),
	},
}
P.Cooldowns = { Z = 8, X = 12, V = 18 }
function P.choose(players, player, id, allow)
	if not allow or not P.Definitions[id] then
		return false
	end
	for _, other in players do
		if other ~= player and other.Team == player.Team and other.Power == id then
			return false
		end
	end
	player.Power = id
	return true
end
function P.move(power, base, last, id, elapsed)
	local m = table.clone(base)
	if power == "Voltage" then
		m.Damage *= 0.85
		if last ~= id and elapsed >= 0.48 and elapsed <= 0.8 then
			m.Recovery *= 0.7
		end
	elseif power == "Rupture" then
		m.Startup *= 1.2
		m.Push *= 1.6
	elseif power == "Singularity" then
		m.Push *= 0.65
		m.Range += 0.5
	elseif power == "Sever" then
		m.Range += 0.4
		if last ~= id and elapsed >= 0.5 and elapsed <= 0.85 then
			m.Recovery *= 0.75
		end
	elseif power == "Inferno" then
		m.Recovery *= 1.08
	elseif power == "Glitch" then
		m.Range += 0.6
		m.Damage *= 0.85
	elseif power == "Resonance" then
		m.Push *= 0.8
	end
	return m
end
return P
