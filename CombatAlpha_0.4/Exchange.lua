-- Disabled integration foundation. One durable ledger is the atomic ownership domain.
-- Production partitioning and migration from cosmetic entitlements remain required.
local Exchange = {}
local categories = {
	GunSkin = true,
	KnifeSkin = true,
	KnifeStyle = true,
	Elimination = true,
	Dash = true,
	Charm = true,
	GunInspect = true,
	KnifeInspect = true,
}
function Exchange.allowed(item)
	return item and categories[item.Category] == true and item.Tradable == true and not item.Free
end
function Exchange.offer(state, user, items)
	if state.phase ~= "Review" or not state.members[user] or #items > 8 then
		return false
	end
	local seen = {}
	for _, id in items do
		if type(id) ~= "string" or seen[id] then
			return false
		end
		seen[id] = true
	end
	state.offers[user] = table.clone(items)
	state.confirmed = {}
	state.revision += 1
	return true
end
function Exchange.confirm(state, user, revision)
	if state.phase ~= "Review" or not state.members[user] or revision ~= state.revision then
		return false
	end
	state.confirmed[user] = true
	for member in state.members do
		if not state.confirmed[member] then
			return false
		end
	end
	state.phase = "Locked"
	return true
end
function Exchange.new(id, a, b)
	assert(a ~= b and type(id) == "string")
	return { id = id, members = { [a] = true, [b] = true }, offers = { [a] = {}, [b] = {} }, confirmed = {}, revision = 0, phase = "Review" }
end
function Exchange.cancel(state)
	if state.phase ~= "Review" then
		return false
	end
	state.phase = "Cancelled"
	return true
end
-- Called only inside UpdateAsync. Entries are unique inventory instances.
-- An empty receiving offer is a gift. Both participants still review and confirm.
function Exchange.apply(ledger, trade, catalog)
	if ledger.transactions[trade.id] then
		return ledger, "Replay"
	end
	if trade.phase ~= "Locked" then
		return nil, "Unconfirmed"
	end
	local members = {}
	for user in trade.members do
		table.insert(members, user)
	end
	if #members ~= 2 then
		return nil, "Participants"
	end
	local transferred = {}
	for _, user in members do
		for _, serial in trade.offers[user] do
			local item = ledger.items[serial]
			if
				transferred[serial]
				or not item
				or item.owner ~= user
				or not Exchange.allowed(catalog[item.cosmetic])
			then
				return nil, "Ownership"
			end
			transferred[serial] = true
		end
	end
	local copy = table.clone(ledger)
	copy.items = table.clone(ledger.items)
	copy.transactions = table.clone(ledger.transactions)
	for i, user in members do
		for _, serial in trade.offers[user] do
			local item = table.clone(ledger.items[serial])
			item.owner = members[3 - i]
			copy.items[serial] = item
		end
	end
	copy.transactions[trade.id] = { members = members, offers = trade.offers }
	return copy, "Committed"
end
function Exchange.commit(storage, key, trade, catalog)
	local result
	local ok = pcall(function()
		storage:UpdateAsync(key, function(old)
			if not old or old.version ~= 1 then
				return nil
			end
			result = Exchange.apply(old, trade, catalog)
			return result
		end)
	end)
	-- An ambiguous failure must retry the same transaction ID.
	return ok and result ~= nil
end
return Exchange
