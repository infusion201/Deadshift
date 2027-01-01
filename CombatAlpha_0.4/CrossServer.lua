local Queue = require(script.Parent.QueueState)
local Config = require(script.Parent.ReleaseConfig)
local Ranked = require(script.Parent.Ranked)
local Season = require(script.Parent.Season)
local Memory = game:GetService("MemoryStoreService")
local Teleport = game:GetService("TeleportService")
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local Run = game:GetService("RunService")
local Cross = {}
function Cross.role()
	if not Config.CrossServer or Run:IsStudio() or Config.MatchPlaceId <= 0 or Config.LobbyPlaceId <= 0 then
		return nil
	end
	if game.PlaceId == Config.LobbyPlaceId and game.PrivateServerId == "" then
		return "Lobby"
	end
	if game.PlaceId == Config.MatchPlaceId and game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0 then
		return "Match"
	end
	return nil
end

function Cross.new(notify)
	local map = Memory:GetHashMap(Config.QueueNamespace)
	local localTickets = {}
	local retryAt = {}
	local departing = {}
	local lobbyAttempts = {}
	Players.PlayerRemoving:Connect(function(player)
		departing[player] = nil
		lobbyAttempts[player] = nil
	end)
	local stateKey = "queue"
	local function mutate(callback)
		local ok, result = pcall(function()
			return map:UpdateAsync(stateKey, function(old)
				local now = os.time()
				local state = Queue.prune(old or { tickets = {}, matches = {} }, now)
				if callback(state, now) then
					return state
				end
				return nil
			end, 1800)
		end)
		return ok and result or nil
	end
	local function read()
		local ok, value = pcall(function()
			return map:GetAsync(stateKey)
		end)
		return ok and value or nil
	end
	local function teleport(players, place, access, matchId)
		local batch = {}
		for _, player in players do
			if player.Parent == Players and not departing[player] then
				table.insert(batch, player)
			end
		end
		if #batch == 0 then
			return false
		end
		local options = Instance.new("TeleportOptions")
		if access then
			options.ReservedServerAccessCode = access
			options:SetTeleportData({ deadshiftMatch = matchId })
		end
		for _, player in batch do
			departing[player] = options
		end
		local ok = pcall(function()
			Teleport:TeleportAsync(place, batch, options)
		end)
		if not ok then
			for _, player in batch do
				if departing[player] == options then
					departing[player] = nil
				end
			end
		end
		return ok
	end
	Teleport.TeleportInitFailed:Connect(function(player, _, message, place)
		departing[player] = nil
		for id, team in pairs(localTickets) do
			if table.find(team, player) then
				retryAt[id] = os.clock() + 5
				break
			end
		end
		if place == Config.LobbyPlaceId and lobbyAttempts[player] and lobbyAttempts[player] < 3 then
			lobbyAttempts[player] += 1
			task.delay(3, function()
				if player.Parent == Players then
					teleport({ player }, Config.LobbyPlaceId)
				end
			end)
		end
		if notify then
			notify(player, "Teleport failed. " .. message)
		end
	end)
	local api = {}
	function api.join(players, mode, rating, eligible)
		local id = Http:GenerateGUID(false)
		local users = {}
		for _, player in players do
			table.insert(users, player.UserId)
		end
		local result = mutate(function(state, now)
			if eligible and not eligible() then
				return false
			end
			return Queue.join(state, id, {
				users = users,
				mode = mode,
				rating = rating or 1000,
				season = mode == "Ranked" and Season.id(Config.SeasonStart, now) or nil,
				joined = now,
				expires = now + 60,
			})
		end)
		if not result then
			return false
		end
		localTickets[id] = table.clone(players)
		return true
	end
	function api.cancel(player)
		for id, team in pairs(localTickets) do
			if not table.find(team, player) then
				continue
			end
			local removed = mutate(function(state)
				local ticket = state.tickets[id]
				if ticket and ticket.match then
					return false
				end
				state.tickets[id] = nil
				return true
			end)
			if removed then
				localTickets[id] = nil
				retryAt[id] = nil
			end
			return removed ~= nil
		end
		return true
	end
	function api.poll(modes)
		if next(localTickets) == nil then
			return
		end
		local snapshot = read()
		if not snapshot then
			return
		end
		for id, team in pairs(localTickets) do
			local ticket = snapshot.tickets[id]
			local match = ticket and ticket.match and snapshot.matches[ticket.match]
			local online = {}
			for _, player in team do
				if player.Parent == Players then
					table.insert(online, player)
				end
			end
			if
				not ticket
				or ticket.expires <= os.time()
				or #online == 0
				or (ticket.mode == "Ranked" and ticket.season ~= Season.id(Config.SeasonStart, os.time()))
			then
				for _, player in online do
					player:SetAttribute("QueuedMode", nil)
				end
				localTickets[id] = nil
				retryAt[id] = nil
			elseif match and os.clock() >= (retryAt[id] or 0) then
				retryAt[id] = os.clock() + 8
				teleport(online, Config.MatchPlaceId, match.access, ticket.match)
			elseif not ticket.match and ticket.expires - os.time() < 35 and #online == #team then
				mutate(function(state, now)
					local current = state.tickets[id]
					if not current or current.match then
						return false
					end
					current.expires = now + 60
					return true
				end)
			end
		end
		for mode, size in pairs(modes) do
			local teams = Queue.pick(snapshot, mode, size, os.time(), mode == "Ranked" and Ranked.window or nil)
			if teams then
				local lease = Http:GenerateGUID(false)
				local acquired = mutate(function(state, now)
					state.leases = state.leases or {}
					if state.leases[mode] and state.leases[mode].untilAt > now then
						return false
					end
					state.leases[mode] = { id = lease, untilAt = now + 20 }
					return true
				end)
				if not acquired then
					break
				end
				local ok, access, privateId = pcall(function()
					return Teleport:ReserveServerAsync(Config.MatchPlaceId)
				end)
				if ok then
					local id = Http:GenerateGUID(false)
					mutate(function(state, now)
						if not state.leases or not state.leases[mode] or state.leases[mode].id ~= lease then
							return false
						end
						return Queue.commit(state, teams, id, {
							access = access,
							privateId = privateId,
							mode = mode,
							season = mode == "Ranked" and Season.id(Config.SeasonStart, now) or nil,
						}, now)
					end)
				end
				break
			end
		end
	end
	function api.admit(player)
		local data = player:GetJoinData().TeleportData
		local id = type(data) == "table" and data.deadshiftMatch
		if type(id) ~= "string" or #id ~= 36 then
			return
		end
		local state
		for attempt = 1, 3 do
			state = read()
			if state then
				break
			end
			if attempt < 3 then
				task.wait(attempt)
			end
		end
		local match = state and state.matches[id]
		if match and match.job and match.job ~= game.JobId then
			return nil
		end
		if Queue.admit(match, game.PrivateServerId, player.UserId, os.time()) then
			return id, match
		end
		return nil
	end
	function api.reconnect(player)
		local state = read()
		if not state then
			return false
		end
		for id, match in pairs(state.matches) do
			if Queue.admit(match, match.privateId, player.UserId, os.time()) then
				return teleport({ player }, Config.MatchPlaceId, match.access, id)
			end
		end
		return false
	end
	function api.claim(id)
		return mutate(function(state)
			local match = state.matches[id]
			if not match or match.privateId ~= game.PrivateServerId or (match.job and match.job ~= game.JobId) then
				return false
			end
			match.job = game.JobId
			match.expires = os.time() + 300
			return true
		end) ~= nil
	end
	function api.finish(id)
		mutate(function(state)
			local match = state.matches[id]
			if not match or match.privateId ~= game.PrivateServerId or (match.job and match.job ~= game.JobId) then
				return false
			end
			state.matches[id] = nil
			for key, ticket in pairs(state.tickets) do
				if ticket.match == id then
					state.tickets[key] = nil
				end
			end
			return true
		end)
	end
	function api.returnLobby(players)
		for _, player in players do
			lobbyAttempts[player] = lobbyAttempts[player] or 1
		end
		return teleport(players, Config.LobbyPlaceId)
	end
	return api
end
return Cross
