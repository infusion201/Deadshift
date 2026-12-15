assert(Ranked.Enabled == false)
for i, rank in Ranked.Ranks do
	assert(string.find(Ranked.rank(rank[2], 5), rank[1], 1, true))
	assert(Ranked.rank(rank[2], 4) == "Unranked")
end
assert(Ranked.rank(1199, 5) == "Gold I")
assert(Ranked.rank(1200, 5) == "Platinum III")
assert(Ranked.expected(1000, 1000) == 0.5)
assert(Ranked.expected(800, 1200) < 0.1)
local p = Ranked.profile()
local members = { 1, 2, 3, 4, 5, 6, 7, 8 }
local function result(id, score)
	return { id = id, valid = true, season = Ranked.Season, queue = "TeamElimination", members = members, score = score, opponent = 1000 }
end
for i = 1, 5 do
	p = assert(Ranked.apply(p, result("match000" .. i, 1), 1))
end
assert(p.played == 5 and p.wins == 5 and p.rp > 1000)
local same, reason = Ranked.apply(p, result("match0005", 1), 1)
assert(same == p and reason == "duplicate")
local lost = Ranked.apply(p, result("match0006", 0), 1)
assert(lost.rp < p.rp and lost.peak == p.peak)
assert(not Ranked.apply(p, result("match0007", 1), 9))
local invalid = result("match0008", 1)
invalid.valid = false
assert(not Ranked.apply(p, invalid, 1))
assert(Ranked.finish(7, 6, 13) == nil and Ranked.finish(8, 6, 14) == "Blue")
assert(Ranked.finish(12, 12, 24) == "Draw")
local list = {}
for i = 1, 8 do
	list[i] = { mmr = 800 + i * 50 }
end
local teams = Ranked.balance(list)
assert(#teams.Blue == 4 and #teams.Red == 4)
assert(Ranked.window(10000) == 400)
local a, b, c = { Team = "Blue" }, { Team = "Blue" }, { Team = "Red" }
assert(Powers.choose({ a, b, c }, a, "Vector", true))
assert(not Powers.choose({ a, b, c }, b, "Vector", true))
assert(Powers.choose({ a, b, c }, c, "Vector", true))
assert(Powers.choose({ a, b, c }, a, "Inferno", true))
assert(Powers.choose({ a, b, c }, b, "Vector", true))
assert(not Powers.choose({ a, b, c }, b, "Sever", false))
for _, power in Powers.Order do
	for _, key in { "Z", "X", "V" } do
		local ability = Powers.Definitions[power][key]
		assert(ability.Startup > 0 and ability.Damage <= 20 and ability.Range <= 80)
	end
	local move = Powers.move(power, Moves.List.Punch, "Kick", "Punch", 0.6)
	assert(move.Damage > 0 and move.Recovery > 0 and move.Range <= 7)
end
print(
	"Passed rank boundaries, placement, duplicate results, invalid results, overtime, team balance and power reservations"
)

for _, id in A.Order do
	local sprint = A.calculate(id, {}).Sprint
	assert(not Movement.canSlide(false, true, sprint, sprint))
	assert(not Movement.canSlide(true, false, sprint, sprint))
	assert(not Movement.canSlide(true, true, 75, sprint))
	assert(Movement.canSlide(true, true, sprint, sprint))
	local start = Movement.slideSpeed(sprint, 0)
	assert(start <= 34 and start > sprint)
	assert(Movement.slideSpeed(sprint, Movement.Duration) < sprint)
	assert(Movement.jumpCarry(sprint, start) <= sprint * 1.08)
end
assert(Config.DashCooldown == 2)
print("Passed slide entry, speed decay, carry caps and dash configuration")
