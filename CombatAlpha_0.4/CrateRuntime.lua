local Config = require(script.Parent.ReleaseConfig)
local Catalog = require(script.Parent.Cosmetics)
local Pools = require(script.Parent.Crates)
return function(remote, cosmetics)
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
		if busy[p] or os.clock() - (last[p] or -10) < 1 then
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
			return action == "CrateOpen" and service.open(p.UserId, id) or service.load(p.UserId)
		end)
		busy[p] = nil
		if p.Parent == players then
			send(p, ok and data or nil)
			if ok and data and action == "CrateOpen" and data.opened[id] then
				remote:FireClient(p, "CrateReward", data.opened[id].reward, data.opened[id].fulfilled)
				remote:FireClient(p, "CosmeticProfile", cosmetics.load(p.UserId), true)
			end
		end
	end)
	players.PlayerRemoving:Connect(function(p)
		busy[p] = nil
		last[p] = nil
	end)
	return function(participants)
		if not enabled then
			return
		end
		local event = game:GetService("HttpService"):GenerateGUID(false)
		for player in participants do
			task.spawn(function()
				service.award(player.UserId, event, "Industrial")
			end)
		end
	end
end
