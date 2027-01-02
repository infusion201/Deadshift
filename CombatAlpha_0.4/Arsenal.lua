-- Timings are seconds. Spread and camera kick are in degrees.
local A = { Limit = 5, Order = { "Wasp", "Raptor", "Breach", "Atlas", "Longshot", "Falcon" } }
A.Knife = { Run = 22, Sprint = 30, Equip = 0.14, Holster = 0.1, Weight = 0 }
A.Guns = {
	Wasp = {
		Class = "SMG",
		Damage = 12,
		Magazine = 32,
		RPM = 900,
		ADS = 0.18,
		Ready = 0.14,
		Reload = 1.7,
		Run = 20,
		Sprint = 27,
		Strafe = 13,
		Weight = 1,
		Range = 46,
		Hip = 2,
		Aim = 0.45,
		Vertical = 0.6,
		Horizontal = 0.42,
		Auto = true,
	},
	Raptor = {
		Class = "AR",
		Damage = 18,
		Magazine = 30,
		RPM = 480,
		ADS = 0.25,
		Ready = 0.20,
		Reload = 1.9,
		Run = 18,
		Sprint = 24,
		Strafe = 10,
		Weight = 3,
		Range = 90,
		Hip = 2.5,
		Aim = 0.22,
		Vertical = 0.9,
		Horizontal = 0.34,
		Auto = true,
	},
	Breach = {
		Class = "Shotgun",
		Damage = 8,
		Pellets = 8,
		Magazine = 5,
		RPM = 75,
		ADS = 0.22,
		Ready = 0.18,
		Reload = 2.2,
		Run = 18,
		Sprint = 25,
		Strafe = 11,
		Weight = 2,
		Range = 18,
		Hip = 5,
		Aim = 3.5,
		Vertical = 3,
		Horizontal = 0.8,
	},
	Atlas = {
		Class = "LMG",
		Damage = 20,
		Magazine = 75,
		RPM = 420,
		ADS = 0.42,
		Ready = 0.35,
		Reload = 4.2,
		Run = 15,
		Sprint = 20,
		Strafe = 7,
		Weight = 6,
		Range = 105,
		Hip = 3,
		Aim = 0.32,
		Vertical = 1,
		Horizontal = 0.5,
		Auto = true,
	},
	Longshot = {
		Class = "Sniper",
		Damage = 75,
		Magazine = 5,
		RPM = 48,
		ADS = 0.45,
		Ready = 0.38,
		Reload = 3,
		Run = 15.5,
		Sprint = 21,
		Strafe = 7.5,
		Weight = 5,
		Range = 200,
		Hip = 6,
		Aim = 0.02,
		Vertical = 4,
		Horizontal = 0.7,
	},
	Falcon = {
		Class = "DMR",
		Damage = 35,
		Magazine = 15,
		RPM = 240,
		ADS = 0.32,
		Ready = 0.26,
		Reload = 2.3,
		Run = 16.5,
		Sprint = 22,
		Strafe = 9,
		Weight = 4,
		Range = 135,
		Hip = 3,
		Aim = 0.1,
		Vertical = 1.6,
		Horizontal = 0.35,
	},
}
A.Slots = { "Optic", "Muzzle", "Barrel", "Underbarrel", "Magazine", "Grip", "Stock", "Module" }
A.Parts = {}
local function add(slot, id, mods, allowed, zoom)
	A.Parts[id] = { Slot = slot, Mods = mods, Allowed = allowed, Zoom = zoom }
end
local precision = { Longshot = true, Falcon = true }
local compact = { Wasp = true, Raptor = true, Breach = true }
for i, id in ipairs({ "Mini", "Reflex", "Holo", "2x", "3x", "4x", "6x", "8x" }) do
	add("Optic", id, { ADS = i * 2, Weight = i }, i >= 7 and precision or nil, ({ 1.1, 1.2, 1.35, 2, 3, 4, 6, 8 })[i])
end
add("Muzzle", "Compensator", { Vertical = -15, ADS = 5, Weight = 2 })
add("Muzzle", "Brake", { Horizontal = -18, Ready = 5 })
add("Muzzle", "Light tip", { Ready = -5, Vertical = 8 })
add("Barrel", "Short", { ADS = -8, Ready = -8, Sprint = 3, Range = -15, Vertical = 8, Horizontal = 8 }, compact)
add("Barrel", "Long", { Range = 20, ADS = 10, Sprint = -5, Weight = 8 })
add("Barrel", "Heavy", { Vertical = -12, Horizontal = -12, Aim = -8, Sprint = -6, ADS = 10, Weight = 10 })
add("Barrel", "Light", { Sprint = 5, Equip = -7, Vertical = 10, Horizontal = 10, Aim = 8 })
add("Underbarrel", "Vertical", { Vertical = -18, ADS = 8 })
add("Underbarrel", "Angled", { Horizontal = -15, Strafe = -5 })
add("Underbarrel", "Handguard", { ADS = -6, Equip = -4, Vertical = 10 })
add("Underbarrel", "Tactical", { Aim = -10, Recovery = -10, Ready = 7 })
add("Magazine", "Extended", { Magazine = 35, Reload = 15, Sprint = -3, ADS = 5, Weight = 6 })
add("Magazine", "Fast", { Reload = -20, Magazine = -15 })
add("Magazine", "Slim", { Run = 3, Equip = -6, Magazine = -20, Weight = -5 })
add("Grip", "Quickdraw", { ADS = -15, Vertical = 10, Horizontal = 10 })
add("Grip", "Sprint", { Ready = -15, Equip = -4, Aim = 10 })
add("Grip", "Stability", { Vertical = -12, Horizontal = -12, ADS = 8 })
add("Grip", "Precision", { Recovery = -15, Aim = -8, Ready = 8 })
add("Stock", "Light stock", { Sprint = 5, Strafe = 8, Vertical = 12, Horizontal = 12, Aim = 6 })
add("Stock", "Heavy stock", { Vertical = -15, Horizontal = -15, Aim = -8, Sprint = -5, Strafe = -10, Weight = 8 })
add("Stock", "Mobile", { Strafe = 10, Horizontal = 10 })
add("Stock", "Collapsed", { Sprint = 8, Ready = -10, Vertical = 18, Horizontal = 18 }, compact)
add("Module", "Focus", { Hip = -20, Weight = 4 })
add("Module", "Align", { Aim = -12, ADS = -4, Strafe = -6 })
A.Examples = {
	Wasp = { "Mini", "Short", "Sprint", "Light stock", "Fast" },
	Raptor = { "Reflex", "Compensator", "Heavy", "Vertical", "Heavy stock" },
	Breach = { "Short", "Sprint", "Light stock", "Fast" },
	Atlas = { "Holo", "Compensator", "Heavy", "Extended", "Stability" },
	Longshot = { "6x", "Long", "Stability", "Heavy stock", "Fast" },
	Falcon = { "2x", "Light", "Quickdraw", "Light stock", "Brake" },
}
A.Min = { ADS = -35, Ready = -35, Vertical = -40, Horizontal = -40, Reload = -25 }
A.Max = { Sprint = 12, Range = 30 }
local gate = require(script.Parent.GateCatalog)
A.Guns.Gatehouse = table.clone(A.Guns.Raptor)
A.Guns.Gatehouse.Weight = 3.1
A.Guns.Gatehouse.Range = 105
A.Examples.Gatehouse = { "Gate02", "Gate08", "Gate22", "Gate26" }
for key, item in gate do
	item.Allowed = { Gatehouse = true }
	A.Parts[key] = item
end
local function calculateGate(g, parts)
	local sums = {}
	for slot, key in parts do
		local item = gate[key]
		if not item or item.Slot ~= slot or g.Count >= A.Limit then
			return nil
		end
		g.Count += 1
		g.Zoom = item.Zoom or g.Zoom
		for stat, amount in item.Scores do
			sums[stat] = (sums[stat] or 0) + amount
		end
	end
	local function factor(stat, low, high)
		return 1 + math.clamp(sums[stat] or 0, low, high) / 100
	end
	g.Model = "Gatehouse"
	g.ADS /= factor("ads", -35, 25)
	g.Ready /= factor("s2f", -30, 30)
	g.Equip /= factor("equip", -30, 30)
	g.Reload /= factor("reload", -30, 30)
	g.Sprint *= factor("sprint", -18, 12)
	g.SideRun = g.Run * factor("strafe", -18, 12)
	g.Strafe *= factor("ads move", -18, 12)
	g.Vertical /= 1 + math.clamp((sums.control or 0) + (sums["v-control"] or 0), -30, 30) / 100
	g.Horizontal /= 1 + math.clamp((sums.control or 0) + (sums["h-control"] or 0), -30, 30) / 100
	g.Hip /= factor("hip", -25, 25)
	g.Aim /= factor("aim", -25, 25)
	g.Recovery /= factor("stab", -25, 25)
	g.Range *= factor("range", -25, 25)
	g.Magazine = math.clamp(math.round(g.Magazine * factor("capacity", -50, 125)), 10, 68)
	g.Conceal = math.clamp(20 + (sums.conceal or 0), 0, 100)
	g.Flash = factor("flash", -75, 50)
	g.Empty = g.Reload * (g.EmptyFactor or 1.16)
	return g
end
function A.calculate(id, parts)
	local base = A.Guns[id]
	if not base or type(parts) ~= "table" then
		return
	end
	local g = table.clone(base)
	g.Zoom = 1
	g.Equip = base.Equip or 0.12 + 0.05 * g.Weight
	g.Holster = base.Holster or 0.07 + 0.025 * g.Weight
	g.Recovery = base.Recovery or 0.24
	g.Reserve = base.Reserve or g.Magazine * 4
	g.SideRun = g.Run
	g.Count = 0
	g.Conceal = 20
	g.Flash = 1
	if id == "Gatehouse" then
		return calculateGate(g, parts)
	end
	local sums = {}
	local count = 0
	for slot, key in pairs(parts) do
		local item = A.Parts[key]
		count += 1
		if count > A.Limit or not item or item.Slot ~= slot or (item.Allowed and not item.Allowed[id]) then
			return
		end
		g.Zoom = item.Zoom or g.Zoom
		for stat, value in pairs(item.Mods) do
			sums[stat] = (sums[stat] or 0) + value
		end
	end
	for stat, value in pairs(sums) do
		g[stat] *= 1 + math.clamp(value, A.Min[stat] or -50, A.Max[stat] or 80) / 100
	end
	g.SideRun = g.Run
	g.Magazine = math.round(g.Magazine)
	g.Sprint = math.min(29.5, g.Sprint)
	g.Empty = g.Reload * (base.EmptyFactor or 1.16)
	g.Count = count
	return g
end
function A.speed(g, sprint, aim, side)
	if aim then
		return g.Strafe
	end
	return sprint and g.Sprint or g.Run + ((g.SideRun or g.Run) - g.Run) * math.clamp(side or 0, 0, 1)
end
function A.hit(g, distance, part)
	local falloff = math.clamp((distance - g.Range) / g.Range, 0, 1)
	local multiplier = part == "Head" and (g.Head or 1.25)
		or (string.find(part, "Torso") or part == "HumanoidRootPart") and 1
		or (g.Limb or 0.85)
	return g.Damage * multiplier * (1 - falloff * (g.Falloff or (g.Pellets and 0.9 or 0.65)))
end
return A
