local Catalog = require(script.Parent.Cosmetics)
local Store = {}
local Settings = require(script.Parent.Settings)
local Receipts = require(script.Parent.Receipts)
function Store.clean(raw)
	if type(raw) ~= "table" or raw.version ~= 1 or type(raw.owned) ~= "table" or type(raw.equipped) ~= "table" then
		return
	end
	local profile = {
		version = 1,
		owned = {},
		equipped = table.clone(Catalog.Defaults),
		receipts = {},
		settings = Settings.clean(raw.settings),
	}
	for id, owned in pairs(raw.owned) do
		if type(id) ~= "string" or owned ~= true then
			return
		end
		-- Retain entitlements for retired catalog entries.
		profile.owned[id] = true
	end
	if raw.receipts ~= nil and type(raw.receipts) ~= "table" then
		return nil
	end
	for id, value in pairs(raw.receipts or {}) do
		if type(id) ~= "string" or value ~= true then
			return nil
		end
		profile.receipts[id] = true
	end
	for category, id in pairs(raw.equipped) do
		if Catalog.selection(profile.owned, category, id) then
			profile.equipped[category] = id
		end
	end
	return profile
end

function Store.empty()
	return { version = 1, owned = {}, equipped = table.clone(Catalog.Defaults) }
end

function Store.new(dataStore, hasBudget, wait)
	local ds = game:GetService("DataStoreService")
	local storage = dataStore or ds:GetDataStore("DeadshiftCosmetics_v1")
	hasBudget = hasBudget or function(requestType)
		return ds:GetRequestBudgetForRequestType(requestType) > 0
	end
	wait = wait or task.wait
	local pending = 0
	local function request(requestType, callback)
		for attempt = 1, 3 do
			if hasBudget(requestType) then
				local ok, value = pcall(callback)
				if ok then
					return true, value
				end
			end
			if attempt < 3 then
				wait(attempt)
			end
		end
		return false
	end
	local service = {}
	function service.load(user)
		local ok, raw = request(Enum.DataStoreRequestType.GetAsync, function()
			return storage:GetAsync(tostring(user))
		end)
		if not ok then
			return nil
		end
		return raw == nil and Store.empty() or Store.clean(raw)
	end
	function service.equip(user, profile, category, id)
		if not profile or not Catalog.selection(profile.owned, category, id) then
			return
		end
		pending += 1
		local ok, raw = request(Enum.DataStoreRequestType.UpdateAsync, function()
			return storage:UpdateAsync(tostring(user), function(old)
				local latest = old == nil and Store.empty() or Store.clean(old)
				if not latest or not Catalog.selection(latest.owned, category, id) then
					return nil
				end
				latest.equipped[category] = id
				return latest
			end)
		end)
		pending -= 1
		return ok and Store.clean(raw) or nil
	end
	function service.updateSettings(user, profile, settings)
		settings = Settings.clean(settings)
		if not profile or not settings then
			return nil
		end
		pending += 1
		local ok, raw = request(Enum.DataStoreRequestType.UpdateAsync, function()
			return storage:UpdateAsync(tostring(user), function(old)
				local latest = old == nil and Store.empty() or Store.clean(old)
				if not latest then
					return nil
				end
				latest.settings = settings
				return latest
			end)
		end)
		pending -= 1
		return ok and Store.clean(raw) or nil
	end
	function service.receipt(user, receiptId, items)
		local ok, value = request(Enum.DataStoreRequestType.UpdateAsync, function()
			return storage:UpdateAsync(tostring(user), function(old)
				local latest = old == nil and Store.empty() or Store.clean(old)
				if not latest or not Receipts.grant(latest, receiptId, items) then
					return nil
				end
				return latest
			end)
		end)
		return ok and value ~= nil and value.receipts[receiptId] == true
	end
	game:BindToClose(function()
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			wait(0.1)
		end
	end)
	return service
end
return Store
