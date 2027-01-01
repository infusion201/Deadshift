local R = {
	Enabled = false,
	Season = "development",
	StartDate = nil,
	EndDate = nil,
	Placements = 5,
	LeaderboardMinimum = 20,
	PartyGap = 600,
	Queues = {
		TeamElimination = { TeamSize = 4, Wins = 7, Enabled = true },
		Duel = { TeamSize = 1, Wins = 7, Enabled = false },
		Duos = { TeamSize = 2, Wins = 7, Enabled = false },
	},
}
R.Ranks = {
	{ "Iron", 0 },
	{ "Bronze", 300 },
	{ "Silver", 600 },
	{ "Gold", 900 },
	{ "Platinum", 1200 },
	{ "Diamond", 1500 },
	{ "Master", 1800 },
	{ "Grandmaster", 2100 },
	{ "APEX", 2500 },
}
function R.rank(rp, played)
	if played < R.Placements then
		return "Unranked"
	end
	for i = #R.Ranks, 1, -1 do
		local rank = R.Ranks[i]
		if rp >= rank[2] then
			return rank[1]
				.. (i <= 7 and " " .. ({ "III", "II", "I" })[math.min(3, math.floor((rp - rank[2]) / 100) + 1)] or "")
		end
	end
	return "Iron III"
end
function R.profile(season)
	return {
		version = 1,
		season = season or R.Season,
		mmr = 1000,
		rp = 1000,
		played = 0,
		wins = 0,
		losses = 0,
		peak = 0,
		processed = {},
		history = {},
	}
end
function R.expected(rating, opponent)
	return 1 / (1 + 10 ^ ((opponent - rating) / 400))
end
function R.apply(old, result, user)
	if type(old) ~= "table" or old.version ~= 1 then
		return nil, "schema"
	end
	if type(result) ~= "table" or result.valid ~= true or result.season ~= old.season or not R.Queues[result.queue] then
		return nil, "result"
	end
	if type(result.id) ~= "string" or #result.id < 8 or type(result.members) ~= "table" then
		return nil, "identity"
	end
	local count, seen = 0, {}
	for _, id in result.members do
		if type(id) ~= "number" or seen[id] then
			return nil, "roster"
		end
		seen[id] = true
		count += 1
	end
	if count ~= R.Queues[result.queue].TeamSize * 2 or not seen[user] then
		return nil, "roster"
	end
	if result.score ~= 0 and result.score ~= 1 then
		return nil, "outcome"
	end
	if type(result.opponent) ~= "number" or result.opponent ~= result.opponent or math.abs(result.opponent) > 10000 then
		return nil, "opponent"
	end
	if old.processed[result.id] then
		return old, "duplicate"
	end
	local p = table.clone(old)
	p.processed = table.clone(old.processed)
	p.history = table.clone(old.history)
	local k = p.played < R.Placements and 120 or 48
	local delta = math.round(k * (result.score - R.expected(p.mmr, result.opponent)))
	p.mmr = math.max(0, p.mmr + delta)
	p.rp = math.max(0, p.rp + delta)
	p.played += 1
	p.wins += result.score
	p.losses += 1 - result.score
	if p.played == R.Placements then
		p.peak = p.rp
	elseif p.played > R.Placements then
		p.peak = math.max(p.peak, p.rp)
	end
	p.processed[result.id] = true
	if result.conduct == "Absent" or result.conduct == "Idle" then
		p.conductCount = (p.conductCount or 0) + 1
		p.restrictedUntil = math.max(p.restrictedUntil or 0, result.ended + math.min(1800, p.conductCount * 300))
	end
	table.insert(
		p.history,
		1,
		{ id = result.id, delta = delta, rp = p.rp, conduct = result.conduct, ended = result.ended }
	)
	if #p.history > 20 then
		table.remove(p.history)
	end
	return p
end
function R.vote(ballots, side, user, now)
	local ballot = ballots[side]
	if not ballot or now >= ballot.start + 60 then
		ballot = { start = now, votes = {} }
		ballots[side] = ballot
	end
	if now >= ballot.start + 30 or ballot.votes[user] then
		return nil
	end
	ballot.votes[user] = true
	local count = 0
	for _ in ballot.votes do
		count += 1
	end
	return count
end
function R.finish(blue, red, rounds)
	if math.max(blue, red) >= 7 and math.abs(blue - red) >= 2 then
		return blue > red and "Blue" or "Red"
	end
	if rounds >= 24 then
		if blue == red then
			return "Draw"
		end
		return blue > red and "Blue" or "Red"
	end
	return nil
end
function R.window(seconds)
	return math.min(400, 100 + math.floor(seconds / 15) * 50)
end
function R.balance(players)
	if #players ~= 8 then
		return
	end
	local sorted = table.clone(players)
	table.sort(sorted, function(a, b)
		return a.mmr > b.mmr
	end)
	local best, difference = nil, math.huge
	for mask = 0, 255 do
		local blue, red, bs, rs = {}, {}, 0, 0
		for i, p in sorted do
			if bit32.band(mask, 2 ^ (i - 1)) ~= 0 then
				table.insert(blue, p)
				bs += p.mmr
			else
				table.insert(red, p)
				rs += p.mmr
			end
		end
		if #blue == 4 and math.abs(bs - rs) < difference then
			best = { Blue = blue, Red = red }
			difference = math.abs(bs - rs)
		end
	end
	return best
end
return R
