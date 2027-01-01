local ticks, sequence = 0, 0
local os = {
	time = function()
		return 100
	end,
	clock = function()
		return ticks
	end,
}
local task = {
	wait = function() end,
	spawn = function() end,
	delay = function() end,
	defer = function(fn, ...)
		fn(...)
	end,
}
local Enum = { DataStoreRequestType = { GetAsync = 1, UpdateAsync = 2 } }
local function copy(x)
	if type(x) ~= "table" then
		return x
	end
	local t = {}
	for k, v in x do
		t[k] = copy(v)
	end
	return t
end
local records = {}
local memory = {}
function memory:UpdateAsync(k, fn)
	local result = fn(copy(records[k]))
	if result then
		records[k] = copy(result)
	end
	return result
end
function memory:GetAsync(k)
	return copy(records[k])
end
function memory:RemoveAsync(k)
	records[k] = nil
end
local function signal()
	return {
		Connect = function(self, fn)
			self.callback = fn
		end,
	}
end
local players = { PlayerRemoving = signal() }
function players:GetPlayerByUserId(id)
	return self[id]
end
local services = {
	Players = players,
	DataStoreService = {
		GetDataStore = function()
			return memory
		end,
	},
	PolicyService = {
		GetPolicyInfoForPlayerAsync = function()
			return { IsPaidItemTradingAllowed = true }
		end,
	},
	HttpService = {
		GenerateGUID = function()
			sequence += 1
			return "transaction" .. sequence
		end,
	},
}
local game = {
	GetService = function(_, name)
		return services[name]
	end,
	BindToClose = function() end,
}
local script = { Parent = {} }
local modules = {}
local function require(name)
	return assert(modules[name])
end
-- MODULES
modules.ReleaseConfig = { Trading = true }
script.Parent.ReleaseConfig = "ReleaseConfig"
local remote = { OnServerEvent = signal() }
function remote:FireClient(p, kind, data)
	p[kind] = copy(data)
end
local cosmetics = modules.CosmeticStore.new(memory, function()
	return true
end)
local function player(id, name)
	players[id] = {
		UserId = id,
		Name = name,
		Parent = players,
		GetAttribute = function(_, k)
			return k == "InLobby"
		end,
	}
	return players[id]
end
local a, b = player(11, "A"), player(22, "B")
assert(cosmetics.receipt(11, "seed1", { "gun5", "gun2" }))
assert(cosmetics.receipt(22, "seed2", { "blade2" }))
modules.TradeRuntime(remote, cosmetics, function(p)
	p.profile = cosmetics.load(p.UserId)
end)
local function action(p, ...)
	ticks += 2
	remote.OnServerEvent.callback(p, ...)
end
action(a, "TradeRequest", 22)
local id = a.TradeState.id
action(b, "TradeAccept", id)
action(a, "TradeOffer", id, "gun5")
action(a, "TradeConfirm", id, 1)
action(b, "TradeOffer", id, "blade2")
assert(not a.TradeState.confirmed)
action(b, "TradeConfirm", id, 2)
action(a, "TradeConfirm", id, 1)
assert(not b.profile)
action(a, "TradeConfirm", id, 2)
assert(a.profile.owned.blade2 and not a.profile.owned.gun5)
assert(b.profile.owned.gun5 and b.profile.transfer.history[id].peer == 11)
action(a, "TradeRequest", 22)
id = b.TradeState.id
action(b, "TradeAccept", id)
action(a, "TradeOffer", id, "gun2")
action(b, "TradeConfirm", id, 1)
action(a, "TradeConfirm", id, 1)
assert(b.profile.owned.gun2 and not a.profile.owned.gun2)
ticks += 6
action(a, "TradeRequest", 22)
action(b, "TradeCancel", b.TradeState.id)
assert(a.TradeNotice == "Exchange cancelled")
print(
	"Passed connected two-player trade requests, stale confirmation rejection, gift, history, Locker refresh and cancellation against mock services"
)
ticks += 6
action(b, "TradeBlock", 11, true)
action(a, "TradeRequest", 22)
assert(a.TradeNotice == "Partner unavailable")
assert(cosmetics.load(22).blocked["11"])
ticks += 6
action(b, "TradeBlock", 11, false)
action(a, "TradeRequest", 22)
assert(b.TradeState.phase == "Invitation")
print("Passed persistent transfer blocking and unblocking")
