local Pools = require(script.Parent.Crates)
local Catalog = require(script.Parent.Cosmetics)
local Service = {}
function Service.new(storage, cosmetics, random)
	local service = {}
	local function update(user, fn)
		local ok, p = pcall(function()
			return storage:UpdateAsync(tostring(user), function(old)
				if old and old.version ~= 1 then
					return nil
				end
				return fn(old or { version = 1, earned = {}, crates = {}, opened = {} })
			end)
		end)
		return ok and p or nil
	end
	function service.award(user, event, kind)
		if not Pools.Definitions[kind] then
			return false
		end
		return update(user, function(p)
			if not p.earned[event] then
				p.earned[event] = true
				p.crates[event] = kind
			end
			return p
		end) ~= nil
	end
	function service.open(user, id)
		local roll = random()
		local p = update(user, function(old)
			if old.opened[id] then
				return old
			end
			local reward = Pools.reward(old.crates[id], roll, Catalog.Items)
			if not reward then
				return nil
			end
			old.opened[id] = { reward = reward, fulfilled = false }
			old.crates[id] = nil
			return old
		end)
		if not p then
			return
		end
		return service.recover(user, p)
	end
	function service.recover(user, p)
		for id, entry in p.opened do
			if not entry.fulfilled then
				if cosmetics.receipt(user, "crate:" .. id, { entry.reward }) then
					p = update(user, function(latest)
						latest.opened[id].fulfilled = true
						return latest
					end)
					if not p then
						return
					end
				end
			end
		end
		return p
	end
	function service.load(user)
		local p = update(user, function(old)
			return old
		end)
		return p and service.recover(user, p)
	end
	return service
end
return Service
