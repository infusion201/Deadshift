local A = require(script.Parent.Arsenal)
local Profiles = {}
function Profiles.clean(data)
	if type(data) ~= "table" or (data.version ~= 1 and data.version ~= 2) or type(data.builds) ~= "table" then
		return
	end
	local result = { version = 2, builds = {} }
	for weapon, slots in pairs(data.builds) do
		if not A.Guns[weapon] or type(slots) ~= "table" then
			return
		end
		result.builds[weapon] = {}
		for key, build in pairs(slots) do
			local index = tonumber(key)
			if not index or index % 1 ~= 0 or index < 1 or index > 5 or type(build) ~= "table" then
				return
			end
			if
				type(build.name) ~= "string"
				or #build.name > 24
				or not build.name:match("^[%w _%-]+$")
				or not A.calculate(weapon, build.parts)
			then
				return
			end
			result.builds[weapon][tostring(index)] =
				{ slot = index, name = build.name, parts = table.clone(build.parts) }
		end
	end
	return result
end
function Profiles.new(store, budget, wait)
	local ds = game:GetService("DataStoreService")
	store = store or ds:GetDataStore("DeadshiftPresets_v2")
	budget = budget
		or function()
			return ds:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync) > 1
		end
	wait = wait or task.wait
	local self = { loaded = {}, pending = 0, busy = {} }
	local function request(fn)
		for attempt = 1, 3 do
			if budget() then
				local ok, value = pcall(fn)
				if ok then
					return true, value
				end
			end
			wait(attempt)
		end
		return false
	end
	function self:load(user)
		local ok, data = request(function()
			return store:UpdateAsync(tostring(user), function(old)
				return old or { version = 2, builds = {} }
			end)
		end)
		local valid = ok and Profiles.clean(data)
		self.loaded[user] = valid ~= nil and valid ~= false
		return valid
	end
	function self:saveSlot(user, weapon, build, complete)
		if not self.loaded[user] or self.busy[user] then
			complete(false)
			return
		end
		local safe = Profiles.clean({ version = 2, builds = { [weapon] = { [tostring(build.slot)] = build } } })
		if not safe then
			complete(false)
			return
		end
		self.busy[user] = true
		self.pending += 1
		task.spawn(function()
			local applied = false
			local ok = request(function()
				return store:UpdateAsync(tostring(user), function(old)
					applied = false
					local data = Profiles.clean(old)
					if not data then
						return nil
					end
					data.builds[weapon] = data.builds[weapon] or {}
					data.builds[weapon][tostring(build.slot)] = safe.builds[weapon][tostring(build.slot)]
					applied = true
					return data
				end)
			end)
			self.busy[user] = nil
			self.pending -= 1
			complete(ok and applied)
		end)
	end
	game:BindToClose(function()
		local deadline = os.clock() + 25
		while self.pending > 0 and os.clock() < deadline do
			wait(0.1)
		end
	end)
	return self
end
return Profiles
