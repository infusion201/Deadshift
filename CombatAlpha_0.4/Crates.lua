-- Earned-only definitions. No purchase, key or odds modifier path.
local Crates = {}
Crates.Definitions = {
	Industrial = { { "gun1", 25 }, { "gun5", 25 }, { "gun3", 25 }, { "ko2", 25 } },
	Voltage = { { "gun7", 25 }, { "gun12", 25 }, { "blade6", 25 }, { "shift2", 25 } },
	Void = { { "blade5", 25 }, { "gun14", 25 }, { "shift4", 25 }, { "blade9", 25 } },
	Celestial = { { "gun11", 50 }, { "blade10", 50 } },
}
function Crates.reward(name, roll, catalog)
	local rows = Crates.Definitions[name]
	if not rows or type(roll) ~= "number" or roll < 0 or roll >= 1 or roll ~= roll then
		return
	end
	local total = 0
	for _, row in rows do
		if not catalog[row[1]] then
			return
		end
		total += row[2]
	end
	if total ~= 100 then
		return
	end
	local cumulative = 0
	for _, row in rows do
		cumulative += row[2]
		if roll * 100 < cumulative then
			return row[1]
		end
	end
end
return Crates
