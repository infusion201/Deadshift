local groups = {}
local baseline = assert(A.calculate("Gatehouse", {}))
local total = 0
for id, option in GateCatalog do
	total += 1
	groups[option.Slot] = (groups[option.Slot] or 0) + 1
	local result = assert(A.calculate("Gatehouse", { [option.Slot] = id }))
	assert(result.Count == 1 and result.Damage == baseline.Damage and result.RPM == baseline.RPM)
	assert(result.Magazine % 1 == 0 and result.Magazine >= 10 and result.Magazine <= 68)
	for _, legacy in A.Order do
		assert(not A.calculate(legacy, { [option.Slot] = id }))
	end
end
assert(total == 44 and groups.Optic == 8 and groups.Barrel == 5 and groups.Stock == 5 and groups.Module == 4)
local compact = assert(A.calculate("Gatehouse", { Barrel = "Gate02", Magazine = "Gate18" }))
assert(math.abs(compact.ADS - baseline.ADS / 1.17) < 0.00001 and compact.Magazine == 21)
assert(math.abs(compact.Range - baseline.Range * 0.82) < 0.0001)
local concealed = assert(A.calculate("Gatehouse", { Muzzle = "Gate12" }))
assert(concealed.Conceal == 65 and math.abs(concealed.Flash - 0.45) < 0.0001)
local stable = assert(
	A.calculate(
		"Gatehouse",
		{ Stock = "Gate09", Barrel = "Gate04", Underbarrel = "Gate26", Grip = "Gate29", Magazine = "Gate22" }
	)
)
assert(math.abs(stable.Vertical - baseline.Vertical / 1.30) < 0.00001 and stable.Magazine == 68)
assert(math.abs(stable.Sprint - baseline.Sprint * 0.82) < 0.00001)
local excess = {
	Stock = "Gate09",
	Barrel = "Gate04",
	Underbarrel = "Gate26",
	Grip = "Gate29",
	Magazine = "Gate22",
	Muzzle = "Gate12",
}
assert(not A.calculate("Gatehouse", excess))
assert(
	not A.calculate("Gatehouse", { Magazine = "Gate01" }) and not A.calculate("Gatehouse", { Magazine = "Extended" })
)
local saved = assert(Profiles.clean({
	version = 2,
	builds = {
		Gatehouse = { ["5"] = { name = "Scout", parts = { Barrel = "Gate02", Magazine = "Gate18" } } },
	},
}))
assert(saved.builds.Gatehouse["5"].parts.Magazine == "Gate18")
print(
	"Passed 44 Gatehouse options, speed conversion, class caps, immutable damage and RPM, weapon-private compatibility and fifth-slot preset validation"
)
