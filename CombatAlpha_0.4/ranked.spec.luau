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
	return {
		id = id,
		valid = true,
		season = Ranked.Season,
		queue = "TeamElimination",
		members = members,
		score = score,
		opponent = 1000,
	}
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
print("Passed slide entry, speed decay, carry caps")

local dash = Dash.state()
assert(not Dash.begin(dash, 0, false))
assert(Dash.begin(dash, 0, true))
assert(Dash.label(dash, 0) == "DASHING")
assert(not Dash.begin(dash, 100, true)) -- running, regardless of elapsed input time
assert(Dash.finish(dash, 0.6))
assert(dash.readyAt == 1.6)
assert(not Dash.finish(dash, 0.9) and dash.readyAt == 1.6)
assert(not Dash.begin(dash, 1.599, true))
assert(Dash.label(dash, 1.599) == "DASH COOLDOWN")
assert(Dash.begin(dash, 1.6, true)) -- no swap or gun interval
assert(Dash.finish(dash, 1.6)) -- quick tap
assert(not Dash.begin(dash, 2.599, true))
assert(Dash.begin(dash, 2.6, true))
assert(Dash.distance(0) == 8 and Dash.distance(0.3) == 16 and Dash.distance(0.6) == 24 and Dash.distance(2) == 24)
local queues = {}
assert(Lobby.toggle(queues, 1, "Duel") == "Duel")
assert(Lobby.toggle(queues, 1, "Duos") == "Duos")
assert(not Lobby.toggle(queues, 1, "Duos"))
assert(not MatchRules.winner({ Blue = 39, Red = 20 }, 40, false))
assert(MatchRules.winner({ Blue = 40, Red = 20 }, 40, false) == "Blue")
assert(MatchRules.winner({ Blue = 20, Red = 20 }, 40, true) == "Draw")
local tag = { team = "Red" }
assert(MatchRules.collect(tag, "Blue") and not MatchRules.collect(tag, "Blue"))
assert(not MatchRules.collect({ team = "Red" }, "Red"))
print("Passed dash end-based cooldown boundaries, exclusive queues and score rules")
assert(MatchRules.escort({ distance = 0.8, time = 300 }, { distance = 0.6, time = 300 }) == "Blue")
assert(MatchRules.escort({ distance = 1, time = 90 }, { distance = 1, time = 88 }) == "Red")
assert(MatchRules.escort({ distance = 0.6, time = 300 }, { distance = 0.6, time = 300 }) == "Draw")

local q = { tickets = {}, matches = {} }
local function ticket(users, mode, joined, season)
	return { users = users, mode = mode, joined = joined, expires = 100, season = season, rating = 1000 }
end
assert(QueueState.join(q, "a", ticket({ 1, 2 }, "Duos", 1)))
assert(not QueueState.join(q, "duplicate", ticket({ 2 }, "Duel", 1)))
assert(QueueState.join(q, "b", ticket({ 3 }, "Duos", 2)))
assert(QueueState.join(q, "c", ticket({ 4 }, "Duos", 3)))
local teams = assert(QueueState.pick(q, "Duos", 2, 5))
assert(QueueState.commit(q, teams, "match", { mode = "Duos", privateId = "server" }, 5))
assert(not QueueState.commit(q, teams, "match2", { mode = "Duos", privateId = "server" }, 5))
assert(QueueState.admit(q.matches.match, "server", 1, 6) == QueueState.admit(q.matches.match, "server", 2, 6))
assert(not QueueState.admit(q.matches.match, "wrong", 1, 6))
assert(not QueueState.admit(q.matches.match, "server", 99, 6))
assert(not QueueState.admit(q.matches.match, "server", 1, 1900))
assert(Season.id(0, 100) == nil)
assert(Season.id(10, 10) == "s10-1")
assert(Season.id(10, 10 + 56 * 86400) == "s10-2")
print("Passed queue isolation, party placement, atomic claim rules, reserved admission and season rollover")

for _, direction in { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 }, { 1, 1 } } do
	local x, z = Dash.horizontal(direction[1], direction[2], 0, -1)
	assert(math.abs(x * x + z * z - 1) < 1e-6)
	assert(x * direction[1] + z * direction[2] > 0)
end
local x, z = Dash.horizontal(0, 0, 0, 0)
assert(x == 0 and z == -1)
x, z = Dash.horizontal(0, 0, 0, 0.2)
assert(x == 0 and z == 1)
print("Passed cardinal/diagonal dash direction and vertically tilted root fallback")
local state = { tickets = {}, matches = {} }
for i, rating in { 900, 900, 900, 900, 1100, 1100, 1100, 1100 } do
	assert(
		QueueState.join(
			state,
			tostring(i),
			{ users = { i }, mode = "Ranked", rating = rating, joined = i, expires = 1000 }
		)
	)
end
local selected = assert(QueueState.pick(state, "Ranked", 4, 120, function()
	return 300
end))
for _, side in selected do
	local sum = 0
	for _, id in side do
		sum += state.tickets[id].rating
	end
	assert(sum == 4000)
end
assert(QueueState.commit(state, selected, "reservation", { mode = "Ranked", privateId = "game" }, 120))
QueueState.prune(state, 245)
assert(not QueueState.join(state, "again", { users = { 1 }, mode = "Ranked" }))
print("Passed balanced ranked ticket assignment and active roster exclusion after ticket expiry")
local ballots = {}
assert(Ranked.vote(ballots, "Red", 1, 120) == 1)
assert(not Ranked.vote(ballots, "Red", 1, 121))
assert(Ranked.vote(ballots, "Blue", 2, 122) == 1)
assert(not Ranked.vote(ballots, "Red", 3, 151))
assert(Ranked.vote(ballots, "Red", 3, 181) == 1)
print("Passed surrender team isolation, repeat vote rejection and ballot expiry")
local violation = result("conduct-01", 0)
violation.ended = 5000
violation.conduct = "Absent"
local penalized = assert(Ranked.apply(p, violation, 1))
assert(penalized.conductCount == 1 and penalized.restrictedUntil == 5300)
assert(Ranked.apply(penalized, violation, 1) == penalized)
local clean = assert(Ranked.apply(p, result("ordinary-01", 0), 1))
assert(clean.restrictedUntil == nil)
print("Passed one-time conduct restrictions and ordinary defeat exemption")
local placement = Ranked.profile()
for i = 1, 5 do
	placement = assert(Ranked.apply(placement, result("lowplacement" .. i, 0), 1))
end
assert(placement.rp < 900 and placement.peak == placement.rp)
print("Passed seasonal peak qualification from the first visible placement")
