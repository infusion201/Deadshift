local candidates = {}
local state = Parties.new()
for i = 1, 12 do
	candidates[i] = { UserId = i }
end
local roster = assert(Parties.pick(state, candidates, 6))
assert(#roster == 12)
local seen = {}
for _, p in roster do
	assert(not seen[p])
	seen[p] = true
end
for _, name in { "TeamElimination", "TeamDeathmatch", "KillConfirmed", "BombDefusal", "PayloadEscort", "FreeForAll" } do
	assert(Config.Modes[name].PerTeam == 4)
	assert(Config.Modes[name .. "12"].PerTeam == 6)
end
local members = {}
for i = 1, 12 do
	local side = i <= 6 and "Blue" or "Red"
	local p = { Team = side }
	table.insert(members, p)
	assert(Powers.choose(members, p, Powers.Order[(i - 1) % 6 + 1], true))
end
assert(not Powers.choose(members, members[2], members[1].Power, true))
print("Passed twelve-player assignment, six unique powers and preserved four-player modes")
