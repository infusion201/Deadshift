local Ranked = require(script.Parent.Ranked)
local Config = require(script.Parent.ReleaseConfig)
local Season = require(script.Parent.Season)
local Data = game:GetService("DataStoreService")
local profiles = Data:GetDataStore("DeadshiftRankedProfiles_v1")
local rewardLedger = Data:GetDataStore("DeadshiftSeasonRewardEligibility_v1")
local board
local Competitive = {}
function Competitive.season()
	return Season.id(Config.SeasonStart, os.time())
end
function Competitive.active()
	return Ranked.Enabled and Competitive.season() ~= nil
end
local function key(user, season)
	return season .. ":" .. user
end
function Competitive.load(user, season)
	local ok, value = pcall(function()
		return profiles:GetAsync(key(user, season))
	end)
	if
		not ok or (value ~= nil and (type(value) ~= "table" or value.season ~= season or type(value.mmr) ~= "number"))
	then
		return nil
	end
	if value then
		return value
	end
	local fresh = Ranked.profile(season)
	local previous = Season.id(Config.SeasonStart, os.time() - Season.Duration)
	if previous and season == Competitive.season() then
		local loaded, prior = pcall(profiles.GetAsync, profiles, key(user, previous))
		if not loaded then
			return nil
		end
		if prior then
			if type(prior) ~= "table" or prior.season ~= previous or type(prior.mmr) ~= "number" then
				return nil
			end
			fresh.mmr = math.round((fresh.mmr + prior.mmr) / 2)
			fresh.rp = fresh.mmr
			fresh.peak = 0
		end
	end
	local saved, profile = pcall(function()
		return profiles:UpdateAsync(key(user, season), function(old)
			return old or fresh
		end)
	end)
	return saved and profile or nil
end
function Competitive.reward(user)
	if not Competitive.active() then
		return nil
	end
	local ok, earned = pcall(rewardLedger.GetAsync, rewardLedger, tostring(user))
	if ok and earned and earned ~= Competitive.season() then
		return earned
	end
	local previous = Season.id(Config.SeasonStart, os.time() - Season.Duration)
	if not previous then
		return nil
	end
	local read, profile = pcall(profiles.GetAsync, profiles, key(user, previous))
	if read and profile and profile.played >= Ranked.LeaderboardMinimum and profile.peak >= 900 then
		return previous
	end
	return nil
end
local function deliver(id, payload)
	local assignment, winner = payload.assignment, payload.winner
	local season = assignment.season
	if winner ~= "Blue" and winner ~= "Red" then
		return
	end
	local members, totals, counts = {}, { 0, 0 }, { 0, 0 }
	for _, member in ipairs(assignment.roster) do
		table.insert(members, member.user)
		totals[member.side] += member.rating
		counts[member.side] += 1
	end
	if counts[1] ~= 4 or counts[2] ~= 4 then
		return
	end
	local complete = true
	local winnerSide = winner == "Blue" and 1 or 2
	local leaderboard = Data:GetOrderedDataStore("DeadshiftRP_" .. season)
	for _, member in ipairs(assignment.roster) do
		local opposite = 3 - member.side
		local result = {
			id = id,
			queue = "TeamElimination",
			conduct = payload.conduct and payload.conduct[tostring(member.user)],
			ended = payload.ended,
			season = season,
			valid = true,
			members = members,
			score = member.side == winnerSide and 1 or 0,
			opponent = totals[opposite] / counts[opposite],
		}
		local ok, value = pcall(function()
			return profiles:UpdateAsync(key(member.user, season), function(old)
				local profile = old or Ranked.profile(season)
				if profile.processed and profile.processed[id] then
					return profile
				end
				return (Ranked.apply(profile, result, member.user))
			end)
		end)
		if not ok or not value then
			complete = false
		elseif value.played >= Ranked.LeaderboardMinimum then
			if value.peak >= 900 then
				local recorded = pcall(function()
					rewardLedger:UpdateAsync(tostring(member.user), function(old)
						return old or season
					end)
				end)
				complete = complete and recorded
			end
			local published = pcall(function()
				leaderboard:SetAsync(tostring(member.user), value.rp)
			end)
			if published then
				-- Detect an older worker publishing after a newer rating. Keep the durable job until repaired.
				local checked, latest = pcall(function()
					return profiles:UpdateAsync(key(member.user, season), function(current)
						return current
					end)
				end)
				published = checked and latest and latest.played == value.played
			end
			complete = complete and published
		end
	end
	return complete
end
local results =
	require(script.Parent.PendingDelivery)(Data:GetDataStore("DeadshiftRankedDelivery_v1"), "rank:", deliver)
if Ranked.Enabled then
	results.start()
end
function Competitive.record(id, assignment, winner, conduct)
	if
		not Competitive.active()
		or (assignment.season ~= Competitive.season() and assignment.season ~= Season.id(
			Config.SeasonStart,
			os.time() - Season.Duration
		))
		or (winner ~= "Blue" and winner ~= "Red")
	then
		return
	end
	local payload = {
		ended = os.time(),
		conduct = conduct,
		assignment = { season = assignment.season, roster = assignment.roster },
		winner = winner,
	}
	for attempt = 1, 3 do
		if results.submit(id, payload) then
			task.defer(results.retry, "rank:" .. id)
			return true
		end
		task.wait(attempt)
	end
	warn("Ranked result could not be journaled", id)
	return false
end

function Competitive.top()
	if not Competitive.active() then
		return {}
	end
	local season = Competitive.season()
	local now = os.clock()
	if board and board.season == season and now - board.time < 60 then
		return board.rows
	end
	local ok, value = pcall(function()
		return Data:GetOrderedDataStore("DeadshiftRP_" .. season):GetSortedAsync(false, 100):GetCurrentPage()
	end)
	if not ok then
		return {}
	end
	board = { season = season, time = now, rows = value }
	return value
end
return Competitive
