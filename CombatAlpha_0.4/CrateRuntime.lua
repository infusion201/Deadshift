local Config = require(script.Parent.ReleaseConfig)
local Pools = require(script.Parent.Crates)
return function(remote, cosmetics, refreshCosmetics)
	local enabled = Config.Crates
	local players = game:GetService("Players")
	local storage = enabled and game:GetService("DataStoreService"):GetDataStore("DeadshiftEarnedCrates_v1")
	local service = enabled
		and require(script.Parent.CrateService).new(storage, cosmetics, function()
			return Random.new():NextNumber()
		end)
	local busy, last = {}, {}
	local function send(p, data)
		remote:FireClient(p, "CrateInventory", data, Pools.Definitions, enabled)
	end
	remote.OnServerEvent:Connect(function(p, action, id)
		if action ~= "CrateList" and action ~= "CrateOpen" then
			return
		end
		if busy[p] or os.clock() - (last[p] or -10) < 0.25 then
			return
		end
		last[p] = os.clock()
		if not enabled then
			send(p, nil)
			return
		end
		if not p:GetAttribute("InLobby") and not p:GetAttribute("InTraining") then
			return
		end
		if action == "CrateOpen" and (type(id) ~= "string" or #id > 120) then
			return
		end
		busy[p] = true
		local ok, data = pcall(function()
			if action == "CrateOpen" then
				return service.open(p.UserId, id)
			end
			return service.load(p.UserId)
		end)
		busy[p] = nil
		if p.Parent == players then
			send(p, ok and data or nil)
			if ok and data and action == "CrateOpen" and data.opened[id] then
				remote:FireClient(
					p,
					"CrateReward",
					data.opened[id].reward,
					data.opened[id].fulfilled,
					data.opened[id].duplicate
				)
				local profile = cosmetics.load(p.UserId)
				if profile and p.Parent == players then
					refreshCosmetics(p, profile)
				end
			end
		end
	end)
	players.PlayerRemoving:Connect(function(p)
		busy[p] = nil
		last[p] = nil
	end)
	local awards
	if enabled then
		awards = require(script.Parent.PendingDelivery)(
			game:GetService("DataStoreService"):GetDataStore("DeadshiftCrateDelivery_v1"),
			"crate:",
			function(id, payload)
				local users = payload.users or payload
				local kind = payload.kind or "Industrial"
				local complete = true
				for _, user in users do
					if
						not service.award(
							user,
							id,
							kind,
							payload.completedAt,
							payload.kills and payload.kills[tostring(user)]
						)
					then
						complete = false
					end
				end
				return complete
			end
		)
		awards.start()
		players.PlayerAdded:Connect(function(p)
			task.defer(service.load, p.UserId)
		end)
	end
	return function(participants, kills)
		if not enabled then
			return
		end
		local event = game:GetService("HttpService"):GenerateGUID(false)
		local users = {}
		for player in participants do
			table.insert(users, player.UserId)
		end
		local pools = { "Industrial", "Voltage", "Void", "Celestial" }
		local payload =
			{ completedAt = os.time(), kills = kills, users = users, kind = pools[Random.new():NextInteger(1, #pools)] }
		for attempt = 1, 3 do
			if awards.submit(event, payload) then
				task.defer(awards.retry, "crate:" .. event)
				return
			end
			task.wait(attempt)
		end
		warn("Crate award could not be journaled", event)
	end
end
