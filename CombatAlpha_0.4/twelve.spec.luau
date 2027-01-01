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
for _, suffix in { "", "12" } do
	local bomb = Config.Modes["BombDefusal" .. suffix]
	local n = bomb.PerTeam
	assert(MatchRules.bombResult(n, n, 89, bomb.RoundSeconds, nil, false) == nil)
	assert(MatchRules.bombResult(n, n, 90, bomb.RoundSeconds, nil, false) == "Defense")
	assert(MatchRules.bombResult(0, n, 101, 90, 130, false) == nil)
	assert(MatchRules.bombResult(0, n, 130, 90, 130, false) == "Attack")
	assert(MatchRules.bombResult(n, 0, 50, 90, nil, false) == "Attack")
	assert(MatchRules.bombResult(n, n, 129, 90, 130, true) == "Defense")
	local limit = Config.Modes["PayloadEscort" .. suffix].RoundSeconds
	local pos, ended = MatchRules.payloadStep(0.5, 1, true, true, limit + 1, limit)
	assert(pos == 0.5 and not ended)
	pos, ended = MatchRules.payloadStep(pos, 0.2, true, false, limit + 2, limit)
	assert(pos > 0.5 and not ended)
	assert(select(2, MatchRules.payloadStep(pos, 0.2, false, false, limit + 3, limit)))
	assert(select(2, MatchRules.payloadStep(pos, 0.2, true, true, limit + 15, limit)))
end
print("Passed both team sizes for bomb defense, planted last stand, defuse and payload contest/overtime")
