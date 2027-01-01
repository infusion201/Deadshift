-- Per-profile escrow with a durable commit decision. All callers retry the same ID.
-- storage implements UpdateAsync. Profiles and journals share a store with key prefixes.
local Journal = {}
function Journal.new(storage, clock)
	local service = {}
	local function update(key, fn)
		local ok, value = pcall(function()
			return storage:UpdateAsync(key, fn)
		end)
		return ok and value or nil
	end
	function service.begin(id, a, b, offers)
		if a == b then
			return
		end
		return update("transaction/" .. id, function(old)
			if old then
				return old
			end
			return { id = id, users = { a, b }, offers = offers, phase = "Preparing", created = clock() }
		end)
	end
	function service.recover(id)
		local tx = update("transaction/" .. id, function(old)
			return old
		end)
		if not tx then
			return false
		end
		if tx.phase == "Done" or tx.phase == "Aborted" then
			return true
		end
		if tx.phase == "Preparing" then
			local valid = true
			for i, user in tx.users do
				local rejected = false
				local profile = update("inventory/" .. user, function(p)
					rejected = false
					if not p or p.version ~= 2 then
						return nil
					end
					if p.lock or p.applied[id] then
						return p
					end
					for _, serial in tx.offers[i] do
						if not p.items[serial] or not p.items[serial].tradable then
							rejected = true
							return p
						end
					end
					for _, incoming in tx.offers[3 - i] do
						if p.items[incoming] then
							rejected = true
							return p
						end
					end
					p.lock = id
					return p
				end)
				if not profile then
					return false
				end
				if rejected or profile.lock ~= id then
					valid = false
					break
				end
			end
			tx = update("transaction/" .. id, function(old)
				if old.phase == "Preparing" then
					old.phase = valid and "Committed" or "Aborting"
				end
				return old
			end)
			if not tx then
				return false
			end
		end
		-- Source escrows remain locked until BOTH destination writes are durable.
		for i, user in tx.users do
			local other = update("inventory/" .. tx.users[3 - i], function(p)
				return p
			end)
			if not other then
				return false
			end
			local profile = update("inventory/" .. user, function(p)
				if not p then
					return nil
				end
				if p.applied[id] then
					return p
				end
				if tx.phase == "Committed" then
					if p.lock ~= id or other.lock ~= id then
						return nil
					end
					for _, serial in tx.offers[3 - i] do
						local item = other.escrow and other.escrow[id] and other.escrow[id][serial]
							or other.items[serial]
						if not item then
							return nil
						end
						p.items[serial] = item
					end
					p.escrow = p.escrow or {}
					p.escrow[id] = {}
					for _, serial in tx.offers[i] do
						p.escrow[id][serial] = p.items[serial]
						p.items[serial] = nil
					end
				end
				p.applied[id] = true
				if tx.phase == "Committed" then
					p.history = p.history or {}
					p.history[id] =
						{ peer = tx.users[3 - i], gave = tx.offers[i], received = tx.offers[3 - i], time = tx.created }
				end
				return p
			end)
			if not profile or not profile.applied[id] then
				return false
			end
		end
		-- A terminal decision precedes unlocking. Recovery can repeat cleanup safely.
		tx = update("transaction/" .. id, function(old)
			old.phase = old.phase == "Committed" and "Finalizing"
				or old.phase == "Aborting" and "Releasing"
				or old.phase
			return old
		end)
		if not tx then
			return false
		end
		for _, user in tx.users do
			if
				not update("inventory/" .. user, function(p)
					if not p then
						return nil
					end
					if p.lock == id then
						p.lock = nil
					end
					if p.escrow then
						p.escrow[id] = nil
					end
					return p
				end)
			then
				return false
			end
		end
		return update("transaction/" .. id, function(old)
			if old.phase == "Finalizing" then
				old.phase = "Done"
			elseif old.phase == "Releasing" then
				old.phase = "Aborted"
			end
			return old
		end) ~= nil
	end
	return service
end
return Journal
